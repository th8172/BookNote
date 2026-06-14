import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    static var preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let ctx = result.container.viewContext

        // 미리보기/시연용 샘플 사용자
        let user = User(context: ctx)
        user.id = UUID()
        user.name = "미리보기"
        user.email = "preview@booknote.app"
        user.passwordHash = ""
        user.createdAt = Date()

        // 미리보기/시연용 샘플 책 + 기록 (위 사용자 소유)
        let samples: [(String, String, String, Int32, Genre, ReadingStatus, Int32)] = [
            ("코스모스", "칼 세이건", "사이언스북스", 720, .science, .reading, 280),
            ("사피엔스", "유발 하라리", "김영사", 636, .humanities, .reading, 120),
            ("총, 균, 쇠", "재레드 다이아몬드", "문학사상", 752, .history, .completed, 752)
        ]
        for (title, author, publisher, total, genre, status, read) in samples {
            let book = Book(context: ctx)
            book.id = UUID()
            book.owner = user
            book.title = title
            book.author = author
            book.publisher = publisher
            book.totalPages = total
            book.genreEnum = genre
            book.statusEnum = status
            book.rating = status == .completed ? 5 : 0
            book.createdAt = Date()
            if status == .completed { book.completedAt = Date() }

            let log = ReadingLog(context: ctx)
            log.id = UUID()
            log.date = Date()
            log.pagesRead = read
            log.book = book
        }
        try? ctx.save()
        return result
    }()

    /// 미리보기 캔버스에서 쓸 첫 사용자(없으면 생성).
    func previewUser() -> User {
        let ctx = container.viewContext
        let request = NSFetchRequest<User>(entityName: "User")
        request.fetchLimit = 1
        if let existing = (try? ctx.fetch(request))?.first { return existing }
        let user = User(context: ctx)
        user.id = UUID()
        user.name = "미리보기"
        user.email = "preview@booknote.app"
        user.passwordHash = ""
        user.createdAt = Date()
        return user
    }

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "BookNote")
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("CoreData store load failed: \(error), \(error.userInfo)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
    }

    func save() {
        let ctx = container.viewContext
        guard ctx.hasChanges else { return }
        do {
            try ctx.save()
        } catch {
            print("CoreData save error: \(error)")
        }
    }
}
