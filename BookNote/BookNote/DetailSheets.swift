import SwiftUI

// MARK: - 페이지 기록 시트

struct LogPagesSheet: View {
    @ObservedObject var book: Book
    let repository: BookRepository
    var onSaved: ((String) -> Void)? = nil
    @Environment(\.presentationMode) private var presentationMode

    @State private var pagesText = ""
    @State private var showOverflowWarning = false
    @State private var showFinishedWarning = false

    private var remaining: Int32 {
        guard book.totalPages > 0 else { return Int32.max }
        return max(0, book.totalPages - book.currentPage)
    }

    private var isFinished: Bool {
        book.totalPages > 0 && remaining <= 0
    }

    private var canSave: Bool {
        guard let pages = Int32(pagesText), pages > 0 else { return false }
        return !isFinished
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("오늘 읽은 페이지 수")) {
                    TextField("예) 25", text: $pagesText)
                        .keyboardType(.numberPad)
                        .disabled(isFinished)
                }
                Section {
                    HStack {
                        Text("현재까지")
                        Spacer()
                        Text("\(book.currentPage)\(book.totalPages > 0 ? " / \(book.totalPages)" : "")p")
                            .foregroundColor(AppColor.textSecondary)
                    }
                    if book.totalPages > 0 {
                        HStack {
                            Text("남은 페이지")
                            Spacer()
                            Text("\(remaining)p")
                                .foregroundColor(isFinished ? .green : AppColor.textSecondary)
                        }
                    }
                }
                if isFinished || showFinishedWarning {
                    Section {
                        Label("이미 완독한 책이라 추가 페이지를 기록할 수 없어요.", systemImage: "checkmark.circle")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                } else if showOverflowWarning {
                    Section {
                        Label("남은 페이지보다 많이 입력했어요. 한 번 더 누르면 남은 페이지만 기록돼요.", systemImage: "exclamationmark.triangle")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                }
            }
            .dismissKeyboardOnTap()
            .navigationBarTitle("페이지 기록", displayMode: .inline)
            .navigationBarItems(
                leading: Button(action: dismiss) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("뒤로")
                    }
                },
                trailing: Button("기록") { save() }
                    .disabled(!canSave)
            )
        }
    }

    private func save() {
        guard let pages = Int32(pagesText), pages > 0 else { return }

        guard !isFinished else {
            showFinishedWarning = true
            Haptics.warning()
            return
        }

        // 총 페이지를 아는 경우, 남은 양을 초과하면 한 번 경고 후 남은 만큼만 기록한다.
        if book.totalPages > 0 && pages > remaining && !showOverflowWarning {
            showOverflowWarning = true
            Haptics.warning()
            return
        }

        let clamped = book.totalPages > 0 ? min(pages, remaining) : pages
        guard clamped > 0 else {
            showFinishedWarning = true
            Haptics.warning()
            return
        }

        repository.addLog(to: book, pages: clamped)
        Haptics.success()
        onSaved?("오늘 \(clamped)p 기록 완료")
        dismiss()
    }

    private func dismiss() { presentationMode.wrappedValue.dismiss() }
}

// MARK: - 인용구 추가 시트

struct AddQuoteSheet: View {
    @ObservedObject var book: Book
    let repository: BookRepository
    var onSaved: ((String) -> Void)? = nil
    @Environment(\.presentationMode) private var presentationMode

    @State private var text = ""
    @State private var pageText = ""

    private var trimmedText: String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var pageValue: Int32 {
        Int32(pageText) ?? 0
    }

    private var isPageValid: Bool {
        guard !pageText.isEmpty, book.totalPages > 0 else { return true }
        return pageValue > 0 && pageValue <= book.totalPages
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("인용구")) {
                    ZStack(alignment: .topLeading) {
                        if text.isEmpty {
                            Text("마음에 남은 문장을 적어보세요")
                                .foregroundColor(Color(UIColor.placeholderText))
                                .padding(.top, 8)
                                .padding(.leading, 4)
                        }
                        TextEditor(text: $text)
                            .frame(minHeight: 120)
                    }
                }
                Section(header: Text("페이지 (선택)")) {
                    TextField("예) 87", text: $pageText)
                        .keyboardType(.numberPad)
                    if !isPageValid {
                        Text("총 페이지(\(book.totalPages)p)를 넘을 수 없어요.")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                }
            }
            .dismissKeyboardOnTap()
            .navigationBarTitle("인용구 추가", displayMode: .inline)
            .navigationBarItems(
                leading: Button(action: dismiss) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("뒤로")
                    }
                },
                trailing: Button("저장") { save() }
                    .disabled(trimmedText.isEmpty || !isPageValid)
            )
        }
    }

    private func save() {
        guard !trimmedText.isEmpty, isPageValid else { return }
        repository.addQuote(to: book, text: trimmedText, page: pageValue)
        Haptics.success()
        onSaved?("인용구가 저장됐어요")
        dismiss()
    }

    private func dismiss() { presentationMode.wrappedValue.dismiss() }
}

// MARK: - 인용구 수정 시트

struct EditQuoteSheet: View {
    @ObservedObject var quote: Quote
    let repository: BookRepository
    var onSaved: ((String) -> Void)? = nil
    @Environment(\.presentationMode) private var presentationMode

    @State private var text = ""
    @State private var pageText = ""

    private var book: Book? { quote.book }

    private var trimmedText: String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var pageValue: Int32 {
        Int32(pageText) ?? 0
    }

    private var isPageValid: Bool {
        guard !pageText.isEmpty, let book = book, book.totalPages > 0 else { return true }
        return pageValue > 0 && pageValue <= book.totalPages
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("인용구")) {
                    TextEditor(text: $text)
                        .frame(minHeight: 120)
                }
                Section(header: Text("페이지 (선택)")) {
                    TextField("예) 87", text: $pageText)
                        .keyboardType(.numberPad)
                    if !isPageValid, let book = book {
                        Text("총 페이지(\(book.totalPages)p)를 넘을 수 없어요.")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                }
            }
            .dismissKeyboardOnTap()
            .navigationBarTitle("인용구 수정", displayMode: .inline)
            .navigationBarItems(
                leading: Button(action: dismiss) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("뒤로")
                    }
                },
                trailing: Button("저장") { save() }
                    .disabled(trimmedText.isEmpty || !isPageValid)
            )
            .onAppear {
                text = quote.text ?? ""
                pageText = quote.page > 0 ? String(quote.page) : ""
            }
        }
    }

    private func save() {
        guard !trimmedText.isEmpty, isPageValid else { return }
        repository.updateQuote(quote, text: trimmedText, page: pageValue)
        Haptics.success()
        onSaved?("인용구가 수정됐어요")
        dismiss()
    }

    private func dismiss() { presentationMode.wrappedValue.dismiss() }
}

// MARK: - 한줄 감상 시트

struct ReviewSheet: View {
    @ObservedObject var book: Book
    let repository: BookRepository
    var onSaved: ((String) -> Void)? = nil
    @Environment(\.presentationMode) private var presentationMode

    @State private var rating: Int = 0
    @State private var oneLine: String = ""

    private var trimmedOneLine: String {
        oneLine.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var canSave: Bool {
        rating > 0 || !trimmedOneLine.isEmpty
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("별점")) {
                    HStack(spacing: 8) {
                        ForEach(1...5, id: \.self) { i in
                            Image(systemName: i <= rating ? "star.fill" : "star")
                                .font(.system(size: 26))
                                .foregroundColor(i <= rating ? .yellow : Color(UIColor.systemGray4))
                                .onTapGesture {
                                    rating = i
                                    Haptics.tap()
                                }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 4)
                }
                Section(header: Text("한줄 감상")) {
                    TextField("이 책을 한 문장으로 남긴다면?", text: $oneLine)
                    if !canSave {
                        Text("별점 또는 한줄 감상 중 하나는 입력해야 저장돼요.")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                }
            }
            .dismissKeyboardOnTap()
            .navigationBarTitle("감상 남기기", displayMode: .inline)
            .navigationBarItems(
                leading: Button(action: dismiss) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("뒤로")
                    }
                },
                trailing: Button("저장") { save() }
                    .disabled(!canSave)
            )
            .onAppear {
                rating = Int(book.rating)
                oneLine = book.oneLineReview ?? ""
            }
        }
    }

    private func save() {
        guard canSave else {
            Haptics.warning()
            return
        }
        repository.setReview(book,
                             oneLine: trimmedOneLine,
                             rating: Int16(rating))
        Haptics.success()
        onSaved?("감상이 저장됐어요")
        dismiss()
    }

    private func dismiss() { presentationMode.wrappedValue.dismiss() }
}

// MARK: - 책 정보 수정 시트

struct EditBookInfoSheet: View {
    @ObservedObject var book: Book
    let repository: BookRepository
    var onSaved: ((String) -> Void)? = nil
    @Environment(\.presentationMode) private var presentationMode

    @State private var totalPagesText = ""
    @State private var genre: Genre = .etc
    @State private var showPageWarning = false

    private var pageValue: Int32 {
        Int32(totalPagesText) ?? 0
    }

    private var canSave: Bool {
        totalPagesText.isEmpty || pageValue >= book.currentPage
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("총 페이지"), footer: Text("현재까지 읽은 페이지보다 작게 줄일 수 없어요.")) {
                    TextField("예) 320", text: $totalPagesText)
                        .keyboardType(.numberPad)
                    if showPageWarning || !canSave {
                        Text("현재 읽은 페이지(\(book.currentPage)p)보다 작게 설정할 수 없어요.")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                }

                Section(header: Text("장르"), footer: Text("알라딘 자동 분류가 맞지 않을 때 직접 수정할 수 있어요.")) {
                    Picker("장르", selection: $genre) {
                        ForEach(Genre.allCases) { g in
                            Text(g.rawValue).tag(g)
                        }
                    }
                }
            }
            .dismissKeyboardOnTap()
            .navigationBarTitle("책 정보 수정", displayMode: .inline)
            .navigationBarItems(
                leading: Button(action: dismiss) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("뒤로")
                    }
                },
                trailing: Button("저장") { save() }
                    .disabled(!canSave)
            )
            .onAppear {
                totalPagesText = book.totalPages > 0 ? String(book.totalPages) : ""
                genre = book.genreEnum
            }
        }
    }

    private func save() {
        guard canSave else {
            showPageWarning = true
            Haptics.warning()
            return
        }

        repository.updateTotalPages(book, to: pageValue)
        repository.updateGenre(book, to: genre)
        Haptics.success()
        onSaved?("책 정보가 수정됐어요")
        dismiss()
    }

    private func dismiss() { presentationMode.wrappedValue.dismiss() }
}
