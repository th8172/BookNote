import Foundation
import CoreData

extension Book {
    var statusEnum: ReadingStatus {
        get { ReadingStatus(rawValue: status) ?? .wishlist }
        set { status = newValue.rawValue }
    }

    var genreEnum: Genre {
        get { Genre(rawValue: genre ?? "") ?? .etc }
        set { genre = newValue.rawValue }
    }

    var displayTitle: String { title ?? "(제목 없음)" }
    var displayAuthor: String { author ?? "(저자 미상)" }

    var currentPage: Int32 {
        guard let set = logs as? Set<ReadingLog> else { return 0 }
        return set.map { $0.pagesRead }.reduce(0, +)
    }

    var progress: Double {
        guard totalPages > 0 else { return 0 }
        return min(Double(currentPage) / Double(totalPages), 1.0)
    }

    var sortedQuotes: [Quote] {
        let set = (quotes as? Set<Quote>) ?? []
        return set.sorted { ($0.createdAt ?? Date.distantPast) > ($1.createdAt ?? Date.distantPast) }
    }

    var sortedLogs: [ReadingLog] {
        let set = (logs as? Set<ReadingLog>) ?? []
        return set.sorted { ($0.date ?? Date.distantPast) > ($1.date ?? Date.distantPast) }
    }
}
