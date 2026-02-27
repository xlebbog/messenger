import Foundation

struct StickerPackDTO: Identifiable, Decodable {
    let id: String
    let title: String
}

struct StickerDTO: Identifiable, Decodable {
    let id: String
    let pack_id: String
    let emoji: String?
    let media_id: String
}

@MainActor
final class StickersViewModel: ObservableObject {
    @Published var packs: [StickerPackDTO] = []
    @Published var stickers: [StickerDTO] = []

    func loadPacks() async {
        let url = APIConfig.baseURL.appendingPathComponent("stickers/packs")
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else { return }
            let decoded = try JSONDecoder().decode([StickerPackDTO].self, from: data)
            packs = decoded
        } catch {
        }
    }

    func loadStickers(for packId: String) async {
        let url = APIConfig.baseURL.appendingPathComponent("stickers/\(packId)")
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else { return }
            let decoded = try JSONDecoder().decode([StickerDTO].self, from: data)
            stickers = decoded
        } catch {
        }
    }
}

