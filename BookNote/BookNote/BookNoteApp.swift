import SwiftUI

@main
struct BookNoteApp: App {
    let persistence: PersistenceController
    @StateObject private var auth: AuthManager

    init() {
        let controller = PersistenceController.shared
        persistence = controller
        _auth = StateObject(wrappedValue: AuthManager(context: controller.container.viewContext))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(\.managedObjectContext, persistence.container.viewContext)
                .environmentObject(auth)
                .accentColor(AppColor.accent)
        }
    }
}

/// 로그인 여부에 따라 인증 화면 / 메인 탭을 분기하는 루트.
struct RootView: View {
    @EnvironmentObject private var auth: AuthManager

    var body: some View {
        if let user = auth.currentUser {
            ContentView(user: user)
        } else {
            AuthView()
        }
    }
}
