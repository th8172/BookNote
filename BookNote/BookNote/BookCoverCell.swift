import SwiftUI

/// 서재 그리드의 책 한 칸: 표지 + 제목 + 진행률.
struct BookCoverCell: View {
    @ObservedObject var book: Book

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            RemoteImage(urlString: book.coverURL)
                .frame(height: 150)
                .frame(maxWidth: .infinity)
                .shadow(color: AppColor.cardShadow, radius: 3, x: 0, y: 2)

            Text(book.displayTitle)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(AppColor.primary)
                .lineLimit(1)

            Text(book.displayAuthor)
                .font(.system(size: 11))
                .foregroundColor(AppColor.textSecondary)
                .lineLimit(1)

            if book.statusEnum == .reading && book.totalPages > 0 {
                ProgressBar(value: book.progress, height: 5)
                Text("\(Int(book.progress * 100))%")
                    .font(.system(size: 10))
                    .foregroundColor(AppColor.textSecondary)
            } else if book.statusEnum == .completed {
                Label("완독", systemImage: "checkmark.seal.fill")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.green)
            }
        }
    }
}
