import Foundation
import Combine

// MARK: - 알라딘 책 검색 API 응답 DTO
// 상품 검색 API: https://www.aladin.co.kr/ttb/api/ItemSearch.aspx
// 카카오와 달리 알라딘은 장르(categoryName)와 페이지 수(subInfo.itemPage)를 함께 제공한다.

/// 알라딘 검색 API 최상위 응답.
struct AladinSearchResponse: Decodable {
    let totalResults: Int?
    let item: [AladinBookItem]?
    // TTB 키 오류 등은 HTTP 200 본문에 errorCode/errorMessage로 담겨 온다.
    let errorCode: Int?
    let errorMessage: String?
}

/// 검색 결과 한 권.
struct AladinBookItem: Decodable, Identifiable {
    let title: String
    let author: String
    let publisher: String
    let pubDate: String?
    let isbn13: String
    let isbn: String
    let cover: String
    let description: String
    let categoryName: String?
    let subInfo: SubInfo?

    /// OptResult=itemPage 로 요청하면 채워지는 부가정보.
    struct SubInfo: Decodable {
        let itemPage: Int?
    }

    enum CodingKeys: String, CodingKey {
        case title, author, publisher, pubDate, isbn13, isbn, cover, description, categoryName, subInfo
    }

    // MARK: - 화면에서 쓰기 쉬운 파생 속성

    /// ISBN13이 비어 있을 수 있어 제목+저자로 보강한 안정적 식별자.
    var id: String {
        if !isbn13.isEmpty { return isbn13 }
        if !isbn.isEmpty { return isbn }
        return "\(title)|\(author)"
    }

    /// 표지 URL. http로 오면 ATS 차단을 피하려고 https로 승격.
    var thumbnail: String {
        cover.replacingOccurrences(of: "http://", with: "https://")
    }

    /// "칼 세이건 (지은이), 홍승수 (옮긴이)" 형태. 비어 있으면 대체 문구.
    var authorText: String {
        author.isEmpty ? "저자 미상" : author
    }

    /// "2020-01-01" → "2020" 형태의 출판연도.
    var publishYear: String? {
        guard let pubDate = pubDate, pubDate.count >= 4 else { return nil }
        return String(pubDate.prefix(4))
    }

    /// 알라딘이 제공하는 총 페이지 수(없을 수 있음). 담기 화면에서 자동 입력에 사용.
    var pageCount: Int? {
        guard let page = subInfo?.itemPage, page > 0 else { return nil }
        return page
    }

    /// categoryName(예: "국내도서>소설/시/희곡>한국소설")을 앱의 장르로 매핑.
    var resolvedGenre: Genre {
        Genre.from(categoryName: categoryName)
    }
}

// MARK: - 네트워크 클라이언트

final class AladinBookAPI {
    static let shared = AladinBookAPI()
    private init() {}

    private let endpoint = "https://www.aladin.co.kr/ttb/api/ItemSearch.aspx"
    private let session = URLSession.shared

    enum APIError: LocalizedError {
        case missingKey
        case invalidURL
        case server(Int)
        case decoding
        case api(String)

        var errorDescription: String? {
            switch self {
            case .missingKey:
                return "알라딘 TTB 키가 설정되지 않았어요. Secrets.swift에 TTB 키를 넣어주세요."
            case .invalidURL:
                return "검색 주소를 만들 수 없어요."
            case .server(let code):
                return "서버 응답 오류가 발생했어요. (코드 \(code))"
            case .decoding:
                return "검색 결과를 해석하지 못했어요."
            case .api(let message):
                return message
            }
        }
    }

    /// 책 제목/저자 등으로 검색. 장르·페이지 수까지 함께 받아 온다.
    func search(query: String) -> AnyPublisher<[AladinBookItem], Error> {
        guard Secrets.isAladinConfigured else {
            return Fail(error: APIError.missingKey).eraseToAnyPublisher()
        }
        guard var components = URLComponents(string: endpoint) else {
            return Fail(error: APIError.invalidURL).eraseToAnyPublisher()
        }
        components.queryItems = [
            URLQueryItem(name: "ttbkey", value: Secrets.aladinTTBKey),
            URLQueryItem(name: "Query", value: query),
            URLQueryItem(name: "QueryType", value: "Keyword"),
            URLQueryItem(name: "SearchTarget", value: "Book"),
            URLQueryItem(name: "MaxResults", value: "30"),
            URLQueryItem(name: "start", value: "1"),
            URLQueryItem(name: "Cover", value: "Big"),
            URLQueryItem(name: "OptResult", value: "itemPage"), // 페이지 수(subInfo.itemPage) 포함
            URLQueryItem(name: "output", value: "js"),          // JSON 응답
            URLQueryItem(name: "Version", value: "20131101")
        ]
        guard let url = components.url else {
            return Fail(error: APIError.invalidURL).eraseToAnyPublisher()
        }

        var request = URLRequest(url: url)
        request.timeoutInterval = 5

        return session.dataTaskPublisher(for: request)
            .tryMap { data, response -> Data in
                guard let http = response as? HTTPURLResponse else {
                    throw APIError.server(-1)
                }
                guard (200..<300).contains(http.statusCode) else {
                    throw APIError.server(http.statusCode)
                }
                return data
            }
            .decode(type: AladinSearchResponse.self, decoder: JSONDecoder())
            .tryMap { response -> [AladinBookItem] in
                if let message = response.errorMessage, !message.isEmpty {
                    throw APIError.api(message)
                }
                return response.item ?? []
            }
            .mapError { error -> Error in
                if error is DecodingError { return APIError.decoding }
                return error
            }
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
}
