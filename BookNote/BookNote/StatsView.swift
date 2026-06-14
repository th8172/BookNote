import SwiftUI
import CoreData

/// 실행 안정성을 최우선으로 한 최소 통계 화면.
/// 기존 커스텀 차트/진행률 계산에서 Xcode 12.5 타입 오류가 반복되어,
/// 통계 화면은 핵심 수치 텍스트 중심으로 단순화했다.
struct StatsView: View {
    let user: User

    @FetchRequest private var logs: FetchedResults<ReadingLog>
    @FetchRequest private var books: FetchedResults<Book>

    init(user: User) {
        self.user = user

        let logRequest = NSFetchRequest<ReadingLog>(entityName: "ReadingLog")
        logRequest.sortDescriptors = [NSSortDescriptor(keyPath: \ReadingLog.date, ascending: true)]
        logRequest.predicate = NSPredicate(format: "book.owner == %@", user)
        _logs = FetchRequest(fetchRequest: logRequest, animation: .default)

        let bookRequest = NSFetchRequest<Book>(entityName: "Book")
        bookRequest.sortDescriptors = [NSSortDescriptor(keyPath: \Book.createdAt, ascending: true)]
        bookRequest.predicate = NSPredicate(format: "owner == %@", user)
        _books = FetchRequest(fetchRequest: bookRequest, animation: .default)
    }

    var body: some View {
        NavigationView {
            List {
                Section(header: Text("요약")) {
                    row(title: "전체 책", value: "\(books.count)권")
                    row(title: "완독", value: "\(completedCount)권")
                    row(title: "총 읽은 페이지", value: "\(totalPagesRead)p")
                }

                Section(header: Text("연속 독서")) {
                    row(title: "현재 기록", value: "\(currentStreak)일")
                    row(title: "최장 기록", value: "\(longestStreak)일")
                }

                Section(header: Text("장르 분포")) {
                    if genreRows.isEmpty {
                        Text("책을 추가하면 장르 분포가 표시됩니다.")
                            .foregroundColor(AppColor.textSecondary)
                    } else {
                        ForEach(genreRows, id: \.0) { item in
                            row(title: item.0, value: "\(item.1)권")
                        }
                    }
                }
            }
            .navigationBarTitle("통계", displayMode: .large)
        }
    }

    private func row(title: String, value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .foregroundColor(AppColor.textSecondary)
        }
    }

    private var completedCount: Int {
        books.filter { $0.statusEnum == .completed }.count
    }

    private var totalPagesRead: Int {
        logs.reduce(0) { $0 + Int($1.pagesRead) }
    }

    private var currentStreak: Int {
        StreakCalculator.currentStreak(from: logs.compactMap { $0.date })
    }

    private var longestStreak: Int {
        StreakCalculator.longestStreak(from: logs.compactMap { $0.date })
    }

    private var genreRows: [(String, Int)] {
        let grouped = Dictionary(grouping: books) { $0.genreEnum.rawValue }
        return grouped
            .map { ($0.key, $0.value.count) }
            .sorted { $0.1 > $1.1 }
    }
}
