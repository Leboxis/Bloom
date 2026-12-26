import SwiftUI
import UIKit

enum BloomColors {
    // MARK: - Surfaces & Borders
    static let bgCanvas = Color.bloomCreamBackground
    static let bgCard = Color.bloomCardSurface
    static let bgCardSecondary = Color.bloomCardSurfaceSecondary
    static let borderSubtle = Color.bloomRoseBorder

    static let canvasBlush = Color.bloomPeach.opacity(0.24)
    static let canvasLavender = Color.bloomLavender.opacity(0.22)
    static let canvasSage = Color.bloomSage.opacity(0.20)
    static let canvasGradient = AppTheme.Gradients.canvasWash
    static let referenceCanvasGradient = LinearGradient(
        colors: [Color(hex: 0xFFF9F7), Color(hex: 0xFBF2F5), Color(hex: 0xF5F0FA)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // MARK: - Typography
    static let textPrimary = Color.bloomTextPrimary
    static let textSecondary = Color.bloomTextSecondary
    static let textTertiary = Color.bloomTextTertiary

    // MARK: - Semantic Accents
    static let accentBleed = Color.bloomRaspberry
    static let accentFollicular = Color.bloomPeach
    static let accentFertile = Color.bloomLavenderInk
    static let accentLuteal = Color.bloomSageInk
    static let accentIntimacy = Color.adaptive(light: 0xC9597A, dark: 0xE57A99)
    static let accentInfo = Color.bloomLavenderInk
    static let accentPrefs = Color.bloomLavenderInk
    static let accentNote = Color.bloomPeachInk
    static let accentDanger = Color.adaptive(light: 0xC44956, dark: 0xE56B78)
    static let neutralBadge = Color.bloomTextSecondary

    // MARK: - CTA Foreground
    static let ctaForeground = Color.adaptive(light: 0xFFF9F7, dark: 0xFFF9F7)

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
