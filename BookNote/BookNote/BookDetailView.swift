import SwiftUI

struct BookDetailView: View {
    @ObservedObject var book: Book
    @Environment(\.managedObjectContext) private var context
    @Environment(\.presentationMode) private var presentationMode

    @State private var showLogSheet = false
    @State private var showQuoteSheet = false
    @State private var showReviewSheet = false
    @State private var showEditBookSheet = false
    @State private var showEditQuoteSheet = false
    @State private var selectedQuote: Quote?
    @State private var showDeleteAlert = false
    @State private var toastMessage: String?

    private var repository: BookRepository { BookRepository(context: context) }

    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    progressSection
                    statusSection
                    readingLogsSection
                    quotesSection
                    reviewSection
                }
                .padding()
                .padding(.bottom, 36)
            }
            .background(Color(UIColor.systemGroupedBackground).ignoresSafeArea())

            if let message = toastMessage {
                ToastView(message: message)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 16)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .navigationBarTitle("", displayMode: .inline)
        .navigationBarItems(trailing: Button {
            showDeleteAlert = true
        } label: {
            Image(systemName: "trash")
                .foregroundColor(.red)
        })
        .alert(isPresented: $showDeleteAlert) {
            Alert(
                title: Text("책 삭제"),
                message: Text("‘\(book.displayTitle)’의 모든 기록이 삭제됩니다. 계속할까요?"),
                primaryButton: .destructive(Text("삭제")) {
                    repository.delete(book)
                    presentationMode.wrappedValue.dismiss()
                },
                secondaryButton: .cancel(Text("취소"))
            )
        }
        .sheet(isPresented: $showLogSheet) {
            LogPagesSheet(book: book, repository: repository, onSaved: showToast)
        }
        .sheet(isPresented: $showQuoteSheet) {
            AddQuoteSheet(book: book, repository: repository, onSaved: showToast)
        }
        .sheet(isPresented: $showReviewSheet) {
            ReviewSheet(book: book, repository: repository, onSaved: showToast)
        }
        .sheet(isPresented: $showEditBookSheet) {
            EditBookInfoSheet(book: book, repository: repository, onSaved: showToast)
        }
        .sheet(isPresented: $showEditQuoteSheet) {
            if let quote = selectedQuote {
                EditQuoteSheet(quote: quote, repository: repository, onSaved: showToast)
            }
        }
    }

    // MARK: - 헤더

    private var header: some View {
        HStack(alignment: .top, spacing: 16) {
            RemoteImage(urlString: book.coverURL)
                .frame(width: 100, height: 140)
                .shadow(color: AppColor.cardShadow, radius: 4, x: 0, y: 3)

            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .top) {
                    Text(book.displayTitle)
                        .font(.title3).bold()
                        .foregroundColor(AppColor.primary)
                    Spacer()
                    Button {
                        showEditBookSheet = true
                    } label: {
                        Image(systemName: "pencil.circle")
                            .foregroundColor(AppColor.accent)
                    }
                    .accessibility(label: Text("책 정보 수정"))
                }
                Text(book.displayAuthor)
                    .font(.subheadline)
                    .foregroundColor(AppColor.textSecondary)
                if let publisher = book.publisher, !publisher.isEmpty {
                    Text(publisher)
                        .font(.caption)
                        .foregroundColor(AppColor.textSecondary)
                }
                HStack(spacing: 6) {
                    tag(book.genreEnum.rawValue, color: book.genreEnum.color)
                    if book.totalPages > 0 {
                        tag("\(book.totalPages)p", color: AppColor.textSecondary)
                    }
                }
                .padding(.top, 4)
            }
        }
    }

    private func tag(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .medium))
            .foregroundColor(.white)
            .padding(.horizontal, 8).padding(.vertical, 3)
            .background(color)
            .cornerRadius(8)
    }

    // MARK: - 진행률

    private var progressSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("진행률")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(AppColor.primary)
                Spacer()
                Text(book.totalPages > 0
                     ? "\(book.currentPage) / \(book.totalPages)p"
                     : "\(book.currentPage)p 읽음")
                    .font(.subheadline)
                    .foregroundColor(AppColor.textSecondary)
            }
            if book.totalPages > 0 {
                ProgressBar(value: book.progress, height: 10, tint: book.statusEnum.tint)
                Text("\(Int(book.progress * 100))% 완료")
                    .font(.caption)
                    .foregroundColor(AppColor.textSecondary)
            }
            Button {
                Haptics.tap()
                showLogSheet = true
            } label: {
                Label(book.totalPages > 0 && book.currentPage >= book.totalPages ? "완독 완료" : "오늘 읽은 페이지 기록",
                      systemImage: book.totalPages > 0 && book.currentPage >= book.totalPages ? "checkmark.circle.fill" : "plus.circle.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(book.totalPages > 0 && book.currentPage >= book.totalPages ? Color.green : AppColor.accent)
                    .cornerRadius(12)
            }
            .disabled(book.totalPages > 0 && book.currentPage >= book.totalPages)
            .padding(.top, 4)
        }
        .cardBackground()
    }

    // MARK: - 상태

    private var statusSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("상태")
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(AppColor.primary)
            Picker("", selection: Binding(
                get: { book.statusEnum },
                set: {
                    repository.updateStatus(book, to: $0)
                    Haptics.tap()
                    showToast("상태가 \($0.label)(으)로 변경됐어요")
                }
            )) {
                ForEach(ReadingStatus.allCases) { status in
                    Text(status.label).tag(status)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
        }
        .cardBackground()
    }

    // MARK: - 독서 기록

    private var readingLogsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("📅 독서 기록")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(AppColor.primary)
                Spacer()
                Text("총 \(book.currentPage)p")
                    .font(.caption)
                    .foregroundColor(AppColor.textSecondary)
            }

            if book.sortedLogs.isEmpty {
                Text("아직 페이지 기록이 없어요.")
                    .font(.subheadline)
                    .foregroundColor(AppColor.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                ForEach(book.sortedLogs.prefix(5), id: \.objectID) { log in
                    ReadingLogRow(log: log) {
                        repository.delete(log)
                        Haptics.success()
                        showToast("독서 기록이 삭제됐어요")
                    }
                }

                if book.sortedLogs.count > 5 {
                    Text("최근 5개 기록만 표시돼요.")
                        .font(.caption)
                        .foregroundColor(AppColor.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
            }
        }
        .cardBackground()
    }

    // MARK: - 인용구

    private var quotesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("📝 인용구")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(AppColor.primary)
                Spacer()
                Button {
                    showQuoteSheet = true
                } label: {
                    Image(systemName: "plus.circle")
                        .foregroundColor(AppColor.accent)
                }
            }

            if book.sortedQuotes.isEmpty {
                Text("아직 기록한 인용구가 없어요.")
                    .font(.subheadline)
                    .foregroundColor(AppColor.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                ForEach(book.sortedQuotes, id: \.objectID) { quote in
                    QuoteRow(quote: quote,
                             onEdit: {
                                selectedQuote = quote
                                showEditQuoteSheet = true
                             },
                             onDelete: {
                                repository.delete(quote)
                                Haptics.success()
                                showToast("인용구가 삭제됐어요")
                             })
                }
            }
        }
        .cardBackground()
    }

    // MARK: - 한줄 감상

    private var reviewSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("⭐️ 한줄 감상")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(AppColor.primary)
                Spacer()
                Button {
                    showReviewSheet = true
                } label: {
                    Text(hasReview ? "수정" : "작성")
                        .font(.subheadline)
                        .foregroundColor(AppColor.accent)
                }
            }
            if hasReview {
                StarRow(rating: Int(book.rating))
                if let review = book.oneLineReview, !review.isEmpty {
                    Text(review)
                        .font(.subheadline)
                        .foregroundColor(AppColor.primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else {
                Text("완독한 책의 별점과 한줄평을 남겨보세요.")
                    .font(.subheadline)
                    .foregroundColor(AppColor.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .cardBackground()
    }

    private var hasReview: Bool {
        (book.oneLineReview?.isEmpty == false) || book.rating > 0
    }

    private func showToast(_ message: String) {
        withAnimation {
            toastMessage = message
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.7) {
            withAnimation {
                if toastMessage == message {
                    toastMessage = nil
                }
            }
        }
    }
}

// MARK: - 독서 기록 한 줄

private struct ReadingLogRow: View {
    let log: ReadingLog
    let onDelete: () -> Void

    private static let formatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "M월 d일"
        return formatter
    }()

    var body: some View {
        HStack {
            Image(systemName: "book.fill")
                .font(.system(size: 14))
                .foregroundColor(AppColor.accent)
            VStack(alignment: .leading, spacing: 2) {
                Text(Self.formatter.string(from: log.date ?? Date()))
                    .font(.subheadline)
                    .foregroundColor(AppColor.primary)
                Text("\(log.pagesRead)p 읽음")
                    .font(.caption)
                    .foregroundColor(AppColor.textSecondary)
            }
            Spacer()
            Button(action: onDelete) {
                Image(systemName: "trash")
                    .font(.system(size: 13))
                    .foregroundColor(Color(UIColor.systemGray3))
            }
        }
        .padding(10)
        .background(Color(UIColor.tertiarySystemGroupedBackground))
        .cornerRadius(10)
    }
}

// MARK: - 인용구 한 줄

private struct QuoteRow: View {
    let quote: Quote
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Rectangle()
                .fill(Color(red: 0.93, green: 0.55, blue: 0.21))
                .frame(width: 3)
                .cornerRadius(2)
            VStack(alignment: .leading, spacing: 3) {
                Text("“\(quote.text ?? "")”")
                    .font(.subheadline)
                    .italic()
                    .foregroundColor(AppColor.primary)
                if quote.page > 0 {
                    Text("p.\(quote.page)")
                        .font(.caption2)
                        .foregroundColor(AppColor.textSecondary)
                }
            }
            Spacer()
            HStack(spacing: 6) {
                Button(action: onEdit) {
                    Image(systemName: "pencil.circle.fill")
                        .font(.system(size: 15))
                        .foregroundColor(AppColor.accent)
                }
                Button(action: onDelete) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 15))
                        .foregroundColor(Color(UIColor.systemGray4))
                }
            }
        }
        .padding(10)
        .background(AppColor.cream)
        .cornerRadius(10)
    }
}

// MARK: - 별점 표시

struct StarRow: View {
    let rating: Int
    var body: some View {
        HStack(spacing: 3) {
            ForEach(1...5, id: \.self) { i in
                Image(systemName: i <= rating ? "star.fill" : "star")
                    .foregroundColor(i <= rating ? .yellow : Color(UIColor.systemGray4))
            }
        }
    }
}

// MARK: - 토스트

private struct ToastView: View {
    let message: String

    var body: some View {
        Text(message)
            .font(.system(size: 14, weight: .semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 11)
            .frame(maxWidth: .infinity)
            .background(Color.black.opacity(0.78))
            .cornerRadius(14)
            .shadow(color: Color.black.opacity(0.16), radius: 8, x: 0, y: 4)
    }
}

// MARK: - 카드 배경 모디파이어

private struct CardBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(UIColor.secondarySystemGroupedBackground))
            .cornerRadius(14)
    }
}

extension View {
    func cardBackground() -> some View { modifier(CardBackground()) }
}
