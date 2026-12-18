import Foundation
import AuthenticationServices
import CryptoKit
import UIKit

struct SpotifyCurrentlyPlayingResponse: Decodable {
    let isPlaying: Bool
    let progressMs: Int?
    let item: SpotifyTrack?
    enum CodingKeys: String, CodingKey { case isPlaying = "is_playing"; case progressMs = "progress_ms"; case item }
}
struct SpotifyTrack: Decodable {
    let name: String; let durationMs: Int; let artists: [SpotifyArtist]; let album: SpotifyAlbum
    enum CodingKeys: String, CodingKey { case name; case durationMs = "duration_ms"; case artists; case album }
}
struct SpotifyArtist: Decodable { let name: String }
struct SpotifyAlbum: Decodable { let images: [SpotifyImage] }
struct SpotifyImage: Decodable { let url: String }
struct SpotifyTokenResponse: Decodable {
    let accessToken: String; let refreshToken: String?; let expiresIn: Int
    enum CodingKeys: String, CodingKey { case accessToken = "access_token"; case refreshToken = "refresh_token"; case expiresIn = "expires_in" }
}

final class SpotifyAuthContextProvider: NSObject, ASWebAuthenticationPresentationContextProviding {
    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows).first(where: \.isKeyWindow) ?? ASPresentationAnchor()
    }
}

@MainActor
final class SpotifyService {
    static let shared = SpotifyService()
    private let clientID = "69e6e4ed963d43c2a904820c4ef4247e"
    private let redirectURI = "notchyx://callback"
    private let callbackScheme = "notchyx"
    private let tokenKey = "notchyx_spotify_access_token"
    private let refreshKey = "notchyx_spotify_refresh_token"
    private var authSession: ASWebAuthenticationSession?
    private let contextProvider = SpotifyAuthContextProvider()

    private var accessToken: String? {
        get { UserDefaults.standard.string(forKey: tokenKey) }
        set { UserDefaults.standard.set(newValue, forKey: tokenKey) }
    }
    private var refreshToken: String? {
        get { UserDefaults.standard.string(forKey: refreshKey) }
        set { UserDefaults.standard.set(newValue, forKey: refreshKey) }
    }
    var isConnected: Bool { accessToken != nil }

    func connect() async throws {
        let verifier = Self.randomVerifier()
        let challenge = Self.codeChallenge(for: verifier)
        var comps = URLComponents(string: "https://accounts.spotify.com/authorize")!
        comps.queryItems = [
            .init(name: "client_id", value: clientID),
            .init(name: "response_type", value: "code"),
            .init(name: "redirect_uri", value: redirectURI),
            .init(name: "code_challenge_method", value: "S256"),
            .init(name: "code_challenge", value: challenge),
            .init(name: "scope", value: "user-read-currently-playing user-read-playback-state user-modify-playback-state")
        ]
        let code: String = try await withCheckedThrowingContinuation { cont in
            let session = ASWebAuthenticationSession(url: comps.url!, callbackURLScheme: callbackScheme) { url, error in
                if let error { cont.resume(throwing: error); return }
                guard let url, let code = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems?.first(where: { $0.name == "code" })?.value else {
                    cont.resume(throwing: URLError(.badServerResponse)); return
                }
                cont.resume(returning: code)
            }
            session.presentationContextProvider = contextProvider
            self.authSession = session
            session.start()
        }
        var req = URLRequest(url: URL(string: "https://accounts.spotify.com/api/token")!)
        req.httpMethod = "POST"
        req.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        req.httpBody = "client_id=\(clientID)&grant_type=authorization_code&code=\(code)&redirect_uri=\(redirectURI)&code_verifier=\(verifier)".data(using: .utf8)
        let (data, _) = try await URLSession.shared.data(for: req)
        let token = try JSONDecoder().decode(SpotifyTokenResponse.self, from: data)
        accessToken = token.accessToken
        if let r = token.refreshToken { refreshToken = r }
    }

    func fetchCurrentlyPlaying() async throws -> SpotifyCurrentlyPlayingResponse? {
        guard let token = accessToken else { return nil }
        var req = URLRequest(url: URL(string: "https://api.spotify.com/v1/me/player/currently-playing")!)
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        let (data, resp) = try await URLSession.shared.data(for: req)
        guard let http = resp as? HTTPURLResponse, http.statusCode == 200 else { return nil }
        return try JSONDecoder().decode(SpotifyCurrentlyPlayingResponse.self, from: data)
    }

    func sendPlaybackCommand(_ endpoint: String, method: String = "POST") async {
        guard let token = accessToken, let url = URL(string: "https://api.spotify.com/v1/me/player/\(endpoint)") else { return }
        var req = URLRequest(url: url)
        req.httpMethod = method
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        _ = try? await URLSession.shared.data(for: req)
    }

    private static func randomVerifier() -> String {
        let chars = Array("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-._~")
        return String((0..<64).map { _ in chars.randomElement()! })
    }

    private static func codeChallenge(for verifier: String) -> String {
        let hashed = SHA256.hash(data: Data(verifier.utf8))
        return Data(hashed).base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }
}
