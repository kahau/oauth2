import Foundation
import SwiftUI

class AuthViewModel: ObservableObject {
    @Published var token: AuthToken?
    @Published var isLoggedIn = false

    func login() {
        if let url = AuthService.shared.buildAuthURL() {
            UIApplication.shared.open(url)
        }
    }

    func handleCallback(url: URL) {
        guard let code = URLComponents(url: url, resolvingAgainstBaseURL: false)?
                .queryItems?.first(where: { $0.name == "code" })?.value else {
            return
        }

        AuthService.shared.exchangeToken(code: code) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let token):
                    self.token = token
                    self.isLoggedIn = true
                case .failure(let error):
                    print("❌ Token exchange failed: \(error)")
                }
            }
        }
    }
}
