import Foundation

struct ChatMessageDTO: Identifiable, Decodable {
    let id: String
    let chat_id: String
    let sender_id: String?
    let type: String
    let content: String
    let created_at: String
    let status: String
}

@MainActor
final class ChatMessagesViewModel: ObservableObject {
    @Published var messages: [ChatMessageDTO] = []
    @Published var isLoading: Bool = false

    private let chatId: String
    private var webSocketTask: URLSessionWebSocketTask?

    init(chatId: String) {
        self.chatId = chatId
    }

    func loadHistory() async {
        guard let tokens = TokenStorage.shared.tokens else { return }
        isLoading = true
        defer { isLoading = false }

        var request = URLRequest(url: APIConfig.baseURL.appendingPathComponent("chats/\(chatId)/messages"))
        request.setValue("Bearer \(tokens.accessToken)", forHTTPHeaderField: "Authorization")

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else { return }
            let decoded = try JSONDecoder().decode([ChatMessageDTO].self, from: data)
            messages = decoded
        } catch {
            // игнорируем на MVP
        }
    }

    func connectWebSocket() {
        guard let tokens = TokenStorage.shared.tokens else { return }
        let url = URL(string: "ws://localhost:4000/ws?token=\(tokens.accessToken)")!
        let task = URLSession.shared.webSocketTask(with: url)
        webSocketTask = task
        task.resume()
        listen()
    }

    private func listen() {
        webSocketTask?.receive { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure:
                return
            case .success(let message):
                if case let .string(text) = message,
                   let data = text.data(using: .utf8),
                   let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let type = json["type"] as? String,
                   type == "message:new",
                   let messageDict = json["message"] as? [String: Any],
                   let messageData = try? JSONSerialization.data(withJSONObject: messageDict),
                   let dto = try? JSONDecoder().decode(ChatMessageDTO.self, from: messageData),
                   dto.chat_id == self.chatId {
                    Task { @MainActor in
                        self.messages.append(dto)
                    }
                }
                self.listen()
            }
        }
    }

    func sendText(_ text: String) async {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        do {
            try await APIClient.shared.sendMessage(chatId: chatId, type: "text", content: text)
        } catch {
            // на MVP можно просто не показывать ошибку
        }
    }

    func sendPhoto(data: Data, mimeType: String) async {
        do {
            let mediaId = try await APIClient.shared.uploadMedia(data: data, mimeType: mimeType)
            let payload: [String: Any] = ["mediaId": mediaId, "mimeType": mimeType]
            let jsonData = try JSONSerialization.data(withJSONObject: payload)
            let jsonString = String(data: jsonData, encoding: .utf8) ?? ""
            try await APIClient.shared.sendMessage(chatId: chatId, type: "photo", content: jsonString)
        } catch {
            // ignore
        }
    }

    func sendVoice(data: Data, duration: TimeInterval) async {
        do {
            let mediaId = try await APIClient.shared.uploadMedia(data: data, mimeType: "audio/m4a")
            let payload: [String: Any] = ["mediaId": mediaId, "mimeType": "audio/m4a", "duration": duration]
            let jsonData = try JSONSerialization.data(withJSONObject: payload)
            let jsonString = String(data: jsonData, encoding: .utf8) ?? ""
            try await APIClient.shared.sendMessage(chatId: chatId, type: "voice", content: jsonString)
        } catch {
            // ignore
        }
    }

    func sendSticker(_ sticker: StickerDTO) async {
        let payload: [String: Any] = ["stickerId": sticker.id, "mediaId": sticker.media_id]
        do {
            let data = try JSONSerialization.data(withJSONObject: payload)
            let jsonString = String(data: data, encoding: .utf8) ?? ""
            try await APIClient.shared.sendMessage(chatId: chatId, type: "sticker", content: jsonString)
        } catch {
        }
    }
}

