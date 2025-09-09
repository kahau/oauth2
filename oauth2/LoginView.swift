import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authVM: AuthViewModel

    var body: some View {
        VStack(spacing: 20) {
            if authVM.isLoggedIn {
                Text("✅ Logged in!")
                Text("Token: \(authVM.token?.accessToken ?? "")")
                    .font(.footnote)
                    .lineLimit(3)
            } else {
                Button(action: {
                    authVM.login()
                }) {
                    Text("Login with GitHub")
                        .padding()
                        .background(Color.black)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
            }
        }
        .padding()
    }
}
