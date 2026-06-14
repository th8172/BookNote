import CoreData

/// CoreData에 대한 모든 쓰기 동작을 한 곳에 모은 리포지토리.
/// 뷰는 이 타입을 통해서만 책/기록/인용구를 생성·수정·삭제한다.
struct BookRepository {
    let context: NSManagedObjectContext
    /// 현재 로그인한 사용자. 책을 담을 때 소유자로 지정하고, 중복 확인도 이 사용자 범위로 한정한다.
    var user: User? = nil

    // MARK: - Book

    /// 이미 같은 책(제목+저자)이 (이 사용자의) 서재에 있는지 확인.
    func contains(_ doc: AladinBookItem) -> Bool {
        let request = NSFetchRequest<Book>(entityName: "Book")
        request.fetchLimit = 1
        if let user = user {
            request.predicate = NSPredicate(
                format: "title == %@ AND author == %@ AND owner == %@", doc.title, doc.authorText, user
            )
        } else {
            request.predicate = NSPredicate(
                format: "title == %@ AND author == %@", doc.title, doc.authorText
            )
        }
        return ((try? context.count(for: request)) ?? 0) > 0
    }

    @discardableResult
    func addBook(from doc: AladinBookItem,
                 totalPages: Int32,
                 status: ReadingStatus,
                 genre: Genre) -> Book {
        let book = Book(context: context)
        book.id = UUID()
        book.owner = user
        book.title = doc.title
        book.author = doc.authorText
        book.publisher = doc.publisher
        book.coverURL = doc.thumbnail
        book.totalPages = max(0, totalPages)
        book.genreEnum = genre
        book.statusEnum = status
        book.rating = 0
        book.createdAt = Date()
        if status == .completed { book.completedAt = Date() }
        save()
        return book
    }

    func updateStatus(_ book: Book, to status: ReadingStatus) {
        book.statusEnum = status
        if status == .completed && book.completedAt == nil {
            book.completedAt = Date()
        }
        if status != .completed {
            book.completedAt = nil
        }
        save()
    }

    func updateGenre(_ book: Book, to genre: Genre) {
        book.genreEnum = genre
        save()
    }

    func updateTotalPages(_ book: Book, to pages: Int32) {
        book.totalPages = max(0, pages)
        normalizeReadingState(for: book)
        save()
    }

    func delete(_ book: Book) {
        context.delete(book)
        save()
    }

    // MARK: - ReadingLog

    /// 오늘(또는 지정일) 읽은 페이지를 기록. 진행률이 끝까지 차면 자동 완독 처리.
    @discardableResult
    func addLog(to book: Book, pages: Int32, date: Date = Date()) -> ReadingLog? {
        let safePages = max(0, pages)
        guard safePages > 0 else { return nil }

        let log = ReadingLog(context: context)
        log.id = UUID()
        log.date = date
        log.pagesRead = safePages
        log.book = book

        // 상태 자동 전이
        if book.statusEnum == .wishlist {
            book.statusEnum = .reading
        }
        if book.totalPages > 0 && book.currentPage + log.pagesRead >= book.totalPages {
            book.statusEnum = .completed
            if book.completedAt == nil { book.completedAt = Date() }
        }
        save()
        return log
    }

    func delete(_ log: ReadingLog) {
        let book = log.book
        context.delete(log)
        save()

        // 잘못 입력한 기록을 삭제하면 진행률과 완독 상태도 다시 맞춘다.
        if let book = book {
            normalizeReadingState(for: book)
            save()
        }
    }

    // MARK: - Quote

    @discardableResult
    func addQuote(to book: Book, text: String, page: Int32) -> Quote {
        let quote = Quote(context: context)
        quote.id = UUID()
        quote.text = text
        quote.page = max(0, page)
        quote.createdAt = Date()
        quote.book = book
        save()
        return quote
    }

    func updateQuote(_ quote: Quote, text: String, page: Int32) {
        quote.text = text
        quote.page = max(0, page)
        save()
    }

    func delete(_ quote: Quote) {
        context.delete(quote)
        save()
    }

    // MARK: - Review

    func setReview(_ book: Book, oneLine: String, rating: Int16) {
        let trimmed = oneLine.trimmingCharacters(in: .whitespacesAndNewlines)
        let safeRating = min(max(rating, 0), 5)
        guard !trimmed.isEmpty || safeRating > 0 else { return }

        book.oneLineReview = trimmed
        book.rating = safeRating
        if book.statusEnum != .completed {
            book.statusEnum = .completed
            if book.completedAt == nil { book.completedAt = Date() }
        }
        save()
    }

    // MARK: - State normalization

    private func normalizeReadingState(for book: Book) {
        guard book.totalPages > 0 else { return }

        let hasReview = (book.oneLineReview?.isEmpty == false) || book.rating > 0
        if book.currentPage >= book.totalPages || hasReview {
            book.statusEnum = .completed
            if book.completedAt == nil { book.completedAt = Date() }
        } else if book.currentPage > 0 {
            book.statusEnum = .reading
            book.completedAt = nil
        } else if book.statusEnum == .completed {
            book.statusEnum = .wishlist
            book.completedAt = nil
        }
    }

    // MARK: - Save

    func save() {
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            print("BookRepository save error: \(error)")
            context.rollback()
        }
    }
}
