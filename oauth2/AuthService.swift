import Foundation

class AuthService {
    static let shared = AuthService()

    private let clientID = "YOUR_CLIENT_ID"   // ⚠️ 换成你 GitHub 的 Client ID
    private let redirectURI = "myapp://oauth/callback" // ⚠️ 换成你 Info.plist 注册的 scheme

    private let tokenURL = "https://github.com/login/oauth/access_token"
    private let authURL = "https://github.com/login/oauth/authorize"

    private var pkce: PKCE?

    func buildAuthURL() -> URL? {
        let pkce = PKCE.generate()
        self.pkce = pkce

        var comps = URLComponents(string: authURL)!
        comps.queryItems = [
            URLQueryItem(name: "client_id", value: clientID),
            URLQueryItem(name: "redirect_uri", value: redirectURI),
            URLQueryItem(name: "scope", value: "user"),
            URLQueryItem(name: "state", value: UUID().uuidString),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "code_challenge", value: pkce.challenge),
            URLQueryItem(name: "code_challenge_method", value: "S256")
        ]
        return comps.url
    }

    func exchangeToken(code: String, completion: @escaping (Result<AuthToken, Error>) -> Void) {
        guard let pkce = pkce else { return }

        var request = URLRequest(url: URL(string: tokenURL)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let body = [
            "client_id": clientID,
            "redirect_uri": redirectURI,
            "grant_type": "authorization_code",
            "code": code,
            "code_verifier": pkce.verifier
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            guard let data = data else { return }
            do {
                let token = try JSONDecoder().decode(AuthToken.self, from: data)
                completion(.success(token))
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
}
