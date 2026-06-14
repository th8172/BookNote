import SwiftUI
import CoreData

struct HomeView: View {
    let user: User
    @EnvironmentObject private var auth: AuthManager

    @FetchRequest private var books: FetchedResults<Book>
    @FetchRequest private var logs: FetchedResults<ReadingLog>

    @State private var showSettings = false

    private let calendar = Calendar.current

    init(user: User) {
        self.user = user

        let bookRequest = NSFetchRequest<Book>(entityName: "Book")
        bookRequest.sortDescriptors = [NSSortDescriptor(keyPath: \Book.createdAt, ascending: false)]
        bookRequest.predicate = NSPredicate(format: "owner == %@", user)
        _books = FetchRequest(fetchRequest: bookRequest, animation: .default)

        let logRequest = NSFetchRequest<ReadingLog>(entityName: "ReadingLog")
        logRequest.sortDescriptors = [NSSortDescriptor(keyPath: \ReadingLog.date, ascending: true)]
        logRequest.predicate = NSPredicate(format: "book.owner == %@", user)
        _logs = FetchRequest(fetchRequest: logRequest, animation: .default)
    }

    private var readingBooks: [Book] {
        books.filter { $0.statusEnum == .reading }
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    welcomeCard

                    sectionHeader("📖 현재 읽는 책")
                    if readingBooks.isEmpty {
                        emptyCard(message: "아직 읽고 있는 책이 없어요.\n검색 탭에서 책을 추가해보세요.")
                    } else {
                        ForEach(readingBooks, id: \.objectID) { book in
                            NavigationLink(destination: BookDetailView(book: book)) {
                                ReadingBookCard(book: book)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }

                    sectionHeader("🔥 연속 독서일")
                    streakCard

                    sectionHeader("📊 이번 달")
                    monthCard
                }
                .padding()
            }
            .background(Color(UIColor.systemGroupedBackground).ignoresSafeArea())
            .navigationBarTitle("BookNote", displayMode: .large)
            .navigationBarItems(trailing: Button {
                showSettings = true
            } label: {
                Image(systemName: "gearshape")
                    .foregroundColor(AppColor.primary)
            })
            .sheet(isPresented: $showSettings) {
                SettingsView()
                    .environmentObject(auth)
            }
        }
    }

    // MARK: - 카드들

    private var welcomeCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("안녕하세요, \(user.name ?? "독서가") 님 👋")
                .font(.headline)
                .foregroundColor(AppColor.primary)
            Text("오늘도 한 페이지를 더 채워볼까요?")
                .font(.subheadline)
                .foregroundColor(AppColor.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            LinearGradient(gradient: Gradient(colors: [AppColor.bgLight, AppColor.cream]),
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .cornerRadius(14)
    }

    private var streakCard: some View {
        HStack(spacing: 12) {
            Text("🔥").font(.system(size: 36))
            VStack(alignment: .leading) {
                Text("\(currentStreak)일")
                    .font(.title2).bold()
                    .foregroundColor(AppColor.primary)
                Text(currentStreak > 0 ? "꾸준히 이어가고 있어요!" : "오늘 기록으로 streak을 시작해보세요")
                    .font(.caption)
                    .foregroundColor(AppColor.textSecondary)
            }
            Spacer()
        }
        .padding()
        .background(AppColor.cream)
        .cornerRadius(12)
    }

    private var monthCard: some View {
        HStack(spacing: 12) {
            Image(systemName: "doc.text.fill")
                .font(.system(size: 30))
                .foregroundColor(AppColor.accent)
            VStack(alignment: .leading) {
                Text("\(pagesThisMonth)p")
                    .font(.title2).bold()
                    .foregroundColor(AppColor.primary)
                Text("이번 달 읽은 페이지")
                    .font(.caption)
                    .foregroundColor(AppColor.textSecondary)
            }
            Spacer()
        }
        .padding()
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(12)
    }

    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 15, weight: .bold))
            .foregroundColor(AppColor.primary)
            .padding(.top, 6)
    }

    private func emptyCard(message: String) -> some View {
        Text(message)
            .font(.subheadline)
            .foregroundColor(AppColor.textSecondary)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 28)
            .background(Color(UIColor.secondarySystemGroupedBackground))
            .cornerRadius(12)
    }

    // MARK: - 계산

    private var currentStreak: Int {
        StreakCalculator.currentStreak(from: logs.compactMap { $0.date })
    }

    private var pagesThisMonth: Int {
        logs.filter { log in
            guard let date = log.date else { return false }
            return calendar.isDate(date, equalTo: Date(), toGranularity: .month)
        }
        .reduce(0) { $0 + Int($1.pagesRead) }
    }
}

// MARK: - 현재 읽는 책 카드

private struct ReadingBookCard: View {
    @ObservedObject var book: Book

    var body: some View {
        HStack(spacing: 12) {
            RemoteImage(urlString: book.coverURL)
                .frame(width: 50, height: 70)

            VStack(alignment: .leading, spacing: 4) {
                Text(book.displayTitle)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(AppColor.primary)
                    .lineLimit(1)
                Text(book.displayAuthor)
                    .font(.caption)
                    .foregroundColor(AppColor.textSecondary)
                    .lineLimit(1)
                if book.totalPages > 0 {
                    ProgressBar(value: book.progress, height: 6)
                        .padding(.top, 2)
                    Text("\(book.currentPage) / \(book.totalPages)p")
                        .font(.system(size: 11))
                        .foregroundColor(AppColor.textSecondary)
                } else {
                    Text("\(book.currentPage)p 읽음")
                        .font(.system(size: 11))
                        .foregroundColor(AppColor.textSecondary)
                }
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 13))
                .foregroundColor(Color(UIColor.systemGray3))
        }
        .padding()
        .background(
            LinearGradient(gradient: Gradient(colors: [AppColor.bgLight, Color(red: 0.9, green: 1.0, blue: 0.98)]),
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .cornerRadius(14)
    }
}

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView(user: PersistenceController.preview.previewUser())
            .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
            .environmentObject(AuthManager(context: PersistenceController.preview.container.viewContext))
    }
}
