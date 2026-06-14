import SwiftUI

struct SearchView: View {
    let user: User
    @Environment(\.managedObjectContext) private var context
    @StateObject private var vm = SearchViewModel()
    @State private var selectedDoc: AladinBookItem?

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                searchBar
                content
            }
            .dismissKeyboardOnTap()
            .background(Color(UIColor.systemGroupedBackground).ignoresSafeArea())
            .navigationBarTitle("책 검색", displayMode: .large)
            .sheet(item: $selectedDoc) { doc in
                AddBookSheet(doc: doc, repository: BookRepository(context: context, user: user))
            }
        }
    }

    // MARK: - 검색창 (iOS 14: .searchable 미지원이라 직접 구현)

    private var searchBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(AppColor.textSecondary)
            TextField("책 제목, 저자를 입력하세요", text: $vm.query, onCommit: vm.searchNow)
                .autocapitalization(.none)
                .disableAutocorrection(true)
            if !vm.query.isEmpty {
                Button {
                    vm.query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(AppColor.textSecondary)
                }
            }
        }
        .padding(10)
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(12)
        .padding(.horizontal)
        .padding(.vertical, 8)
    }

    // MARK: - 상태별 본문

    @ViewBuilder
    private var content: some View {
        if !Secrets.isAladinConfigured {
            infoState(
                icon: "key.fill",
                title: "API 키 설정 필요",
                message: "Secrets.swift 파일에 알라딘 TTB 키를\n넣으면 검색이 활성화됩니다."
            )
        } else if vm.isLoading {
            Spacer()
            ProgressView("검색 중…")
            Spacer()
        } else if let error = vm.errorMessage {
            infoState(icon: "exclamationmark.triangle", title: "검색 오류", message: error)
        } else if vm.didSearch && vm.results.isEmpty {
            infoState(icon: "tray", title: "검색 결과 없음", message: "다른 검색어로 시도해보세요.")
        } else if vm.results.isEmpty {
            infoState(
                icon: "magnifyingglass.circle",
                title: "어떤 책을 찾고 계신가요?",
                message: "제목이나 저자를 입력하면\n알라딘 책 검색 결과가 나타납니다."
            )
        } else {
            resultList
        }
    }

    private var resultList: some View {
        ScrollView {
            LazyVStack(spacing: 10) {
                ForEach(vm.results) { doc in
                    Button {
                        Haptics.tap()
                        selectedDoc = doc
                    } label: {
                        SearchResultRow(doc: doc)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 16)
        }
    }

    private func infoState(icon: String, title: String, message: String) -> some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: icon)
                .resizable().scaledToFit()
                .frame(width: 60, height: 60)
                .foregroundColor(AppColor.accent.opacity(0.4))
            Text(title)
                .font(.headline)
                .foregroundColor(AppColor.primary)
            Text(message)
                .font(.subheadline)
                .foregroundColor(AppColor.textSecondary)
                .multilineTextAlignment(.center)
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding()
    }
}

// MARK: - 검색 결과 한 줄

private struct SearchResultRow: View {
    let doc: AladinBookItem

    var body: some View {
        HStack(spacing: 12) {
            RemoteImage(urlString: doc.thumbnail)
                .frame(width: 46, height: 64)

            VStack(alignment: .leading, spacing: 3) {
                Text(doc.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(AppColor.primary)
                    .lineLimit(2)
                Text(doc.authorText)
                    .font(.caption)
                    .foregroundColor(AppColor.textSecondary)
                    .lineLimit(1)
                HStack(spacing: 4) {
                    if !doc.publisher.isEmpty {
                        Text(doc.publisher)
                    }
                    if let year = doc.publishYear {
                        Text("· \(year)")
                    }
                }
                .font(.caption2)
                .foregroundColor(AppColor.textSecondary)
                .lineLimit(1)
            }

            Spacer()

            Image(systemName: "plus.circle.fill")
                .font(.system(size: 22))
                .foregroundColor(AppColor.accent)
        }
        .padding(10)
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(12)
    }
}

struct SearchView_Previews: PreviewProvider {
    static var previews: some View {
        SearchView(user: PersistenceController.preview.previewUser())
            .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
    }
}
