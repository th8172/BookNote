import SwiftUI

/// 검색 결과를 탭하면 뜨는 "내 서재에 담기" 시트.
/// 알라딘 API가 장르(categoryName)와 페이지 수(itemPage)를 주므로,
/// 사용자가 직접 입력하지 않고 자동으로 채워준다. (필요하면 수정 가능)
struct AddBookSheet: View {
    let doc: AladinBookItem
    let repository: BookRepository

    @Environment(\.presentationMode) private var presentationMode

    @State private var totalPagesText = ""
    @State private var genre: Genre = .etc
    @State private var status: ReadingStatus = .reading
    @State private var showDuplicateAlert = false
    @State private var didPrefill = false

    private var alreadyExists: Bool { repository.contains(doc) }

    var body: some View {
        NavigationView {
            Form {
                Section {
                    HStack(spacing: 14) {
                        RemoteImage(urlString: doc.thumbnail)
                            .frame(width: 60, height: 84)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(doc.title)
                                .font(.headline)
                                .foregroundColor(AppColor.primary)
                                .lineLimit(3)
                            Text(doc.authorText)
                                .font(.subheadline)
                                .foregroundColor(AppColor.textSecondary)
                            if !doc.publisher.isEmpty {
                                Text(doc.publisher)
                                    .font(.caption)
                                    .foregroundColor(AppColor.textSecondary)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section(
                    header: Text("총 페이지"),
                    footer: Text(doc.pageCount != nil
                        ? "알라딘에서 가져온 페이지 수예요. 필요하면 수정하세요."
                        : "알라딘에 페이지 정보가 없어요. 직접 입력해 주세요.")
                ) {
                    TextField("예) 320", text: $totalPagesText)
                        .keyboardType(.numberPad)
                }

                Section(
                    header: Text("장르"),
                    footer: Text("알라딘 분류를 기준으로 자동 선택돼요. 필요하면 바꿀 수 있어요.")
                ) {
                    Picker("장르", selection: $genre) {
                        ForEach(Genre.allCases) { g in
                            Text(g.rawValue).tag(g)
                        }
                    }
                }

                Section(header: Text("상태")) {
                    Picker("상태", selection: $status) {
                        ForEach(ReadingStatus.allCases) { s in
                            Text(s.label).tag(s)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }

                if alreadyExists {
                    Section {
                        Label("이미 서재에 있는 책이에요.", systemImage: "info.circle")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                }
            }
            .dismissKeyboardOnTap()
            .navigationBarTitle("서재에 담기", displayMode: .inline)
            .navigationBarItems(
                leading: Button(action: dismiss) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("뒤로")
                    }
                },
                trailing: Button("담기") { addBook() }
                    .disabled(false)
            )
            .onAppear {
                // 알라딘이 제공한 장르·페이지 수를 한 번만 자동으로 채운다.
                guard !didPrefill else { return }
                didPrefill = true
                genre = doc.resolvedGenre
                if let pages = doc.pageCount {
                    totalPagesText = String(pages)
                }
            }
            .alert(isPresented: $showDuplicateAlert) {
                Alert(
                    title: Text("이미 담긴 책"),
                    message: Text("이 책은 이미 서재에 있어요. 그래도 추가할까요?"),
                    primaryButton: .default(Text("추가")) { performAdd() },
                    secondaryButton: .cancel(Text("취소"))
                )
            }
        }
    }

    private func addBook() {
        if alreadyExists {
            showDuplicateAlert = true
        } else {
            performAdd()
        }
    }

    private func performAdd() {
        let pages = Int32(totalPagesText) ?? 0
        repository.addBook(from: doc, totalPages: pages, status: status, genre: genre)
        Haptics.success()
        dismiss()
    }

    private func dismiss() {
        presentationMode.wrappedValue.dismiss()
    }
}
