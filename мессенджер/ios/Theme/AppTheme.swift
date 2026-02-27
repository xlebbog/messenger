import SwiftUI

final class AppTheme: ObservableObject {
    struct Colors {
        let primary = Color(hex: "#7C3AED")      // насыщенный фиолетовый
        let primarySoft = Color(hex: "#A855F7")  // мягкий фиолетовый
        let background = Color(hex: "#050816")
        let backgroundSecondary = Color(hex: "#0F172A")
        let accent = Color(hex: "#E5E7EB")
        let incomingBubble = Color(hex: "#1F2933")
        let outgoingBubble = Color(hex: "#7C3AED")
    }

    let colors = Colors()
}

extension Color {
    init(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")

        var rgb: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&rgb)

        let r = Double((rgb & 0xFF0000) >> 16) / 255.0
        let g = Double((rgb & 0x00FF00) >> 8) / 255.0
        let b = Double(rgb & 0x0000FF) / 255.0

        self.init(red: r, green: g, blue: b)
    }
}

