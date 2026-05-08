import SwiftUI

enum AppTheme {
    static let midnight = Color(hex: "070B12")
    static let deepNavy = Color(hex: "0B1420")
    static let panel = Color(hex: "101C29")
    static let panelSoft = Color(hex: "17283A")

    static let mint = Color(hex: "7AF7D0")
    static let mintDim = Color(hex: "2DAE8B")
    static let amber = Color(hex: "F6B85A")
    static let moon = Color(hex: "EAF7FF")
    static let rose = Color(hex: "FF8FA3")

    static let textPrimary = Color(hex: "F3FBFF")
    static let textSecondary = Color(hex: "9BB3C5")
    static let border = Color.white.opacity(0.10)
    static let scanLine = Color(hex: "7AF7D0").opacity(0.22)

    static let backgroundGradient = LinearGradient(
        colors: [midnight, Color(hex: "061016"), deepNavy],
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
