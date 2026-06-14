import SwiftUI
import Combine

/// iOS 14에는 `AsyncImage`가 없으므로 URLSession + Combine으로 직접 구현한 이미지 로더.
final class ImageLoader: ObservableObject {
    @Published var image: UIImage?

    private var cancellable: AnyCancellable?
    private static let cache = NSCache<NSURL, UIImage>()

    func load(_ urlString: String) {
        guard image == nil, let url = URL(string: urlString) else { return }

        if let cached = ImageLoader.cache.object(forKey: url as NSURL) {
            image = cached
            return
        }

        cancellable = URLSession.shared.dataTaskPublisher(for: url)
            .map { UIImage(data: $0.data) }
            .replaceError(with: nil)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] image in
                guard let image = image else { return }
                ImageLoader.cache.setObject(image, forKey: url as NSURL)
                self?.image = image
            }
    }

    func cancel() { cancellable?.cancel() }
}

/// 표지 이미지를 비동기로 불러오고, 없으면 그라데이션 플레이스홀더를 보여주는 뷰.
struct RemoteImage: View {
    let urlString: String?
    var cornerRadius: CGFloat = 6

    @StateObject private var loader = ImageLoader()

    var body: some View {
        Group {
            if let image = loader.image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                placeholder
            }
        }
        .clipped()
        .cornerRadius(cornerRadius)
        .onAppear {
            if let urlString = urlString { loader.load(urlString) }
        }
        .onDisappear { loader.cancel() }
    }

    private var placeholder: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.98, green: 0.71, blue: 0.81),
                    Color(red: 0.72, green: 0.58, blue: 0.96)
                ]),
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            Image(systemName: "book.closed.fill")
                .foregroundColor(.white.opacity(0.85))
        }
    }
}
