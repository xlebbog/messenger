import Foundation

struct ChatSummary: Identifiable, Decodable {
    let id: String
    let is_direct: Bool
    let created_at: String
    let last_message: String?
}

@MainActor
final class ChatsViewModel: ObservableObject {
    @Published var chats: [ChatSummary] = []
    @Published var isLoading: Bool = false

    func loadChats() async {
        guard let tokens = TokenStorage.shared.tokens else { return }
        isLoading = true
        defer { isLoading = false }

        var request = URLRequest(url: APIConfig.baseURL.appendingPathComponent("chats"))
        request.setValue("Bearer \(tokens.accessToken)", forHTTPHeaderField: "Authorization")

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
                return
            }
            let decoded = try JSONDecoder().decode([ChatSummary].self, from: data)
            chats = decoded
        } catch {
            // для MVP просто игнорируем ошибку
        }
    }
}

