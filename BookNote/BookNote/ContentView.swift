import SwiftUI

struct ContentView: View {
    let user: User
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(user: user)
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("홈")
                }
                .tag(0)

            SearchView(user: user)
                .tabItem {
                    Image(systemName: "magnifyingglass")
                    Text("검색")
                }
                .tag(1)

            LibraryView(user: user)
                .tabItem {
                    Image(systemName: "books.vertical.fill")
                    Text("서재")
                }
                .tag(2)

            StatsView(user: user)
                .tabItem {
                    Image(systemName: "chart.bar.fill")
                    Text("통계")
                }
                .tag(3)
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView(user: PersistenceController.preview.previewUser())
            .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
            .environmentObject(AuthManager(context: PersistenceController.preview.container.viewContext))
    }
}
