import SwiftUI

enum AppTheme {
    // Backgrounds
    static let darkBg = Color(hex: "0A0E0A")
    static let cardBg = Color(hex: "121A12")
    static let cardLight = Color(hex: "1A261A")

    // Spy neon green (night vision)
    static let neonGreen = Color(hex: "39FF14")
    static let dimGreen = Color(hex: "1B7A0A")
    static let scanLine = Color(hex: "39FF14").opacity(0.3)

    // Accents
    static let amber = Color(hex: "FFB300")
    static let catEye = Color(hex: "FFEB3B")
    static let danger = Color(hex: "FF1744")

    // Text
    static let textPrimary = Color(hex: "E8FFE8")
    static let textSecondary = Color(hex: "7AAF7A")
    static let border = Color(hex: "39FF14").opacity(0.15)

    static let backgroundGradient = LinearGradient(
        colors: [darkBg, Color(hex: "050A05"), Color(hex: "0A120A")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex)
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        self.init(
            red: Double((rgb >> 16) & 0xFF) / 255,
            green: Double((rgb >> 8) & 0xFF) / 255,
            blue: Double(rgb & 0xFF) / 255
        )
    }
}
