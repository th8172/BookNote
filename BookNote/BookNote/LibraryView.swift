import SwiftUI
import CoreData

struct LibraryView: View {
    let user: User
    @Environment(\.managedObjectContext) private var context

    @FetchRequest private var books: FetchedResults<Book>

    @State private var selectedStatus: ReadingStatus = .reading

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    init(user: User) {
        self.user = user
        let request = NSFetchRequest<Book>(entityName: "Book")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Book.createdAt, ascending: false)]
        request.predicate = NSPredicate(format: "owner == %@", user)
        _books = FetchRequest(fetchRequest: request, animation: .default)
    }

    private var filteredBooks: [Book] {
        books.filter { $0.statusEnum == selectedStatus }
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                Picker("", selection: $selectedStatus) {
                    ForEach(ReadingStatus.allCases) { status in
                        Text(status.label).tag(status)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()

                if filteredBooks.isEmpty {
                    emptyState
                } else {
                    grid
                }
            }
            .background(Color(UIColor.systemGroupedBackground).ignoresSafeArea())
            .navigationBarTitle("내 서재", displayMode: .large)
        }
    }

    private var grid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 18) {
                ForEach(filteredBooks, id: \.objectID) { book in
                    NavigationLink(destination: BookDetailView(book: book)) {
                        BookCoverCell(book: book)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding()

            Text("총 \(filteredBooks.count)권")
                .font(.caption)
                .foregroundColor(AppColor.textSecondary)
                .padding(.bottom, 16)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: selectedStatus.icon)
                .resizable().scaledToFit()
                .frame(width: 56, height: 56)
                .foregroundColor(AppColor.accent.opacity(0.4))
            Text("아직 ‘\(selectedStatus.label)’ 책이 없어요")
                .font(.subheadline)
                .foregroundColor(AppColor.textSecondary)
            Text("검색 탭에서 책을 추가해보세요.")
                .font(.caption)
                .foregroundColor(AppColor.textSecondary)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct LibraryView_Previews: PreviewProvider {
    static var previews: some View {
        LibraryView(user: PersistenceController.preview.previewUser())
            .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
    }
}
