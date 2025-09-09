import Foundation
import CryptoKit

struct PKCE {
    let verifier: String
    let challenge: String

    static func generate() -> PKCE {
        let verifier = Self.randomURLSafe(64)
        let challenge = Data(SHA256.hash(data: verifier.data(using: .ascii)!))
            .base64URLEncodedString()
        return PKCE(verifier: verifier, challenge: challenge)
    }

    private static func randomURLSafe(_ length: Int) -> String {
        let chars = Array("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-._~")
        return (0..<length).map { _ in chars.randomElement()! }.joined()
    }
}

extension Data {
    func base64URLEncodedString() -> String {
        base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }
}