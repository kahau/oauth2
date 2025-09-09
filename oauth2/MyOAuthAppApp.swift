import SwiftUI

@main
struct MyOAuthAppApp: App {
    @StateObject private var authVM = AuthViewModel()

    var body: some Scene {
        WindowGroup {
            LoginView()
                .environmentObject(authVM)
                .onOpenURL { url in
                    // 处理回调 URL
                    authVM.handleCallback(url: url)
                }
        }
    }
}
