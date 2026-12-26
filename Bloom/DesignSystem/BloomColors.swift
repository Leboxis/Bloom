import SwiftUI
import UIKit

enum BloomColors {
    // MARK: - Surfaces & Borders
    static let bgCanvas = Color.adaptive(light: 0xF4F2EE, dark: 0x121214)
    static let bgCard = Color.adaptive(light: 0xFAF9F6, dark: 0x1E1E21)
    static let bgCardSecondary = Color.adaptive(light: 0xECEAE5, dark: 0x27272B)
    static let borderSubtle = Color.adaptive(light: 0xE4E1DA, dark: 0x2E2E33)

    static let canvasBlush = Color.adaptive(light: 0xF1DCE5, dark: 0x251820)
    static let canvasLavender = Color.adaptive(light: 0xECE5F1, dark: 0x1D1924)
    static let canvasSage = Color.adaptive(light: 0xDFE9E1, dark: 0x152019)
    static let canvasGradient = LinearGradient(
        stops: [
            .init(color: canvasBlush, location: 0.0),
            .init(color: canvasLavender, location: 0.38),
            .init(color: bgCanvas, location: 0.72),
            .init(color: canvasSage, location: 1.0)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    static let referenceCanvasGradient = LinearGradient(
        colors: [Color(hex: 0xFFF4F7), Color(hex: 0xF4F8F5), Color(hex: 0xF2F0F7)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // MARK: - Typography
    static let textPrimary = Color.adaptive(light: 0x1C1B19, dark: 0xF2F0EC)
    static let textSecondary = Color.adaptive(light: 0x686159, dark: 0x9A9790)
    static let textTertiary = Color.adaptive(light: 0xA39F98, dark: 0x63615C)

    // MARK: - Semantic Accents
    static let accentBleed = Color.adaptive(light: 0x7D3B54, dark: 0x994B68)
    static let accentFertile = Color.adaptive(light: 0x5E7D63, dark: 0x739679)
    static let accentLuteal = Color.adaptive(light: 0x75628B, dark: 0x8F7AA8)
    static let accentIntimacy = Color.adaptive(light: 0x9E5268, dark: 0xB5657D)
    static let accentInfo = Color.adaptive(light: 0x5A6D8C, dark: 0x748BB0)
    static let accentPrefs = Color.adaptive(light: 0x6B5FA8, dark: 0x8477C2)
    static let accentNote = Color.adaptive(light: 0xA88B4A, dark: 0xC2A35E)
    static let accentDanger = Color.adaptive(light: 0xB84A39, dark: 0xD45D4B)
    static let neutralBadge = Color.adaptive(light: 0x8C8881, dark: 0x6D6A65)

    // MARK: - CTA Foreground
    static let ctaForeground = Color.adaptive(light: 0xFAF9F6, dark: 0x121214)

    // MARK: - Reference Calendar Palette (IMG_8233.JPG)
    enum ReferenceCalendar {
        static let primaryText = Color(hex: 0x111111)
        static let fertileTeal = Color(hex: 0x3C8D99)
        static let periodCoral = Color(hex: 0xF45D81)
        static let intimacyHeart = Color(hex: 0xD94343)
        static let loggedDot = Color(hex: 0xA8A8A8)
    }
}

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }

    static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            let r = CGFloat((hex >> 16) & 0xFF) / 255.0
            let g = CGFloat((hex >> 8) & 0xFF) / 255.0
            let b = CGFloat(hex & 0xFF) / 255.0
            return UIColor(red: r, green: g, blue: b, alpha: 1.0)
        })
    }
}
