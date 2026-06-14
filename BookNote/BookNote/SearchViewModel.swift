import Foundation
import Combine

/// 검색어 입력을 디바운스해서 알라딘 책 API를 호출하는 ViewModel.
final class SearchViewModel: ObservableObject {
    @Published var query: String = ""
    @Published private(set) var results: [AladinBookItem] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var didSearch = false

    private let api = AladinBookAPI.shared
    private var bag = Set<AnyCancellable>()
    private var searchCancellable: AnyCancellable?

    init() {
        $query
            .debounce(for: .milliseconds(400), scheduler: DispatchQueue.main)
            .removeDuplicates()
            .sink { [weak self] text in
                self?.runSearch(text)
            }
            .store(in: &bag)
    }

    /// 키보드의 "검색" 버튼 등에서 즉시 호출.
    func searchNow() {
        runSearch(query)
    }

    private func runSearch(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            searchCancellable?.cancel()
            results = []
            errorMessage = nil
            isLoading = false
            didSearch = false
            return
        }

        isLoading = true
        errorMessage = nil
        didSearch = true

        // 이전 요청 취소 후 새 요청 시작.
        searchCancellable = api.search(query: trimmed)
            .sink(receiveCompletion: { [weak self] completion in
                guard let self = self else { return }
                self.isLoading = false
                if case .failure(let error) = completion {
                    self.results = []
                    self.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] documents in
                self?.results = documents
            })
    }
}
