import Foundation

struct APIConfig {
    static let baseURL = URL(string: "http://localhost:4000")!
}

struct AuthTokens: Codable {
    let accessToken: String
    let refreshToken: String
}

final class TokenStorage {
    private let accessKey = "messenger.accessToken"
    private let refreshKey = "messenger.refreshToken"

    static let shared = TokenStorage()

    private init() {}

    var tokens: AuthTokens? {
        get {
            let access = UserDefaults.standard.string(forKey: accessKey)
            let refresh = UserDefaults.standard.string(forKey: refreshKey)
            if let access, let refresh {
                return AuthTokens(accessToken: access, refreshToken: refresh)
            }
            return nil
        }
        set {
            if let newValue {
                UserDefaults.standard.set(newValue.accessToken, forKey: accessKey)
                UserDefaults.standard.set(newValue.refreshToken, forKey: refreshKey)
            } else {
                UserDefaults.standard.removeObject(forKey: accessKey)
                UserDefaults.standard.removeObject(forKey: refreshKey)
            }
        }
    }

    var currentUserId: String? {
        guard let token = tokens?.accessToken else { return nil }
        let parts = token.split(separator: ".")
        guard parts.count >= 2 else { return nil }
        var payload = String(parts[1])
        // base64url -> base64
        payload = payload.replacingOccurrences(of: "-", with: "+")
        payload = payload.replacingOccurrences(of: "_", with: "/")
        while payload.count % 4 != 0 {
            payload.append("=")
        }
        guard let data = Data(base64Encoded: payload),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        return json["sub"] as? String
    }
}

enum APIError: Error {
    case network
    case server(String)
    case decoding
}

final class APIClient {
    static let shared = APIClient()

    private let session: URLSession

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 15
        session = URLSession(configuration: config)
    }

    func login(username: String, password: String) async throws -> AuthTokens {
        let url = APIConfig.baseURL.appendingPathComponent("auth/login")
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body: [String: Any] = ["username": username, "password": password]
        request.httpBody = try JSONSerialization.data(withJSONObject: body, options: [])

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIError.network }
        guard (200..<300).contains(http.statusCode) else {
            let serverMessage = String(data: data, encoding: .utf8) ?? ""
            throw APIError.server(serverMessage)
        }

        struct Response: Codable {
            let accessToken: String
            let refreshToken: String
        }

        do {
            let decoded = try JSONDecoder().decode(Response.self, from: data)
            let tokens = AuthTokens(accessToken: decoded.accessToken, refreshToken: decoded.refreshToken)
            TokenStorage.shared.tokens = tokens
            return tokens
        } catch {
            throw APIError.decoding
        }
    }

    func uploadMedia(data: Data, mimeType: String) async throws -> String {
        guard let tokens = TokenStorage.shared.tokens else { throw APIError.network }
        var request = URLRequest(url: APIConfig.baseURL.appendingPathComponent("media/upload"))
        request.httpMethod = "POST"
        request.setValue("Bearer \(tokens.accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue(mimeType, forHTTPHeaderField: "Content-Type")
        let (responseData, response) = try await session.upload(for: request, from: data)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            let serverMessage = String(data: responseData, encoding: .utf8) ?? ""
            throw APIError.server(serverMessage)
        }
        struct UploadResponse: Codable { let id: String }
        let decoded = try JSONDecoder().decode(UploadResponse.self, from: responseData)
        return decoded.id
    }

    func sendMessage(chatId: String, type: String, content: String) async throws {
        guard let tokens = TokenStorage.shared.tokens else { throw APIError.network }
        var request = URLRequest(url: APIConfig.baseURL.appendingPathComponent("chats/\(chatId)/messages"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(tokens.accessToken)", forHTTPHeaderField: "Authorization")
        let body: [String: Any] = ["type": type, "content": content]
        request.httpBody = try JSONSerialization.data(withJSONObject: body, options: [])
        let (_, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw APIError.network
        }
    }
}

