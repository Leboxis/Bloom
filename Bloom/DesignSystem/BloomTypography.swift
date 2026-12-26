import SwiftUI

enum BloomTypography {
    static let heroPhase = Font.system(size: 38, weight: .regular, design: .serif).italic()
    static let sheetTitle = Font.system(size: 28, weight: .bold, design: .default)
    static let analyticsTitle = Font.system(size: 24, weight: .bold, design: .default)
    static let screenHeader = Font.system(size: 22, weight: .semibold, design: .default)
    static let modalHeader = Font.system(size: 22, weight: .bold, design: .default)
    static let monthTitle = Font.system(size: 20, weight: .bold, design: .default)
    static let sectionTitle = Font.system(size: 18, weight: .semibold, design: .default)
    static let navTitle = Font.system(size: 17, weight: .semibold, design: .default)
    static let bodyLarge = Font.system(size: 16, weight: .regular, design: .default)
    static let bodyMedium = Font.system(size: 15, weight: .regular, design: .default)
    static let bodySmall = Font.system(size: 14, weight: .regular, design: .default)
    static let caption = Font.system(size: 13, weight: .regular, design: .default)
    static let micro = Font.system(size: 12, weight: .regular, design: .default)
    static let overline = Font.system(size: 11, weight: .medium, design: .default)

    static let donutNumber = Font.system(size: 34, weight: .bold, design: .default)
    static let kpiLarge = Font.system(size: 26, weight: .bold, design: .default)
    static let kpiMedium = Font.system(size: 22, weight: .bold, design: .default)
}

enum BloomGeometry {
    static let heroRadius: CGFloat = 22
    static let cardRadius: CGFloat = 18
    static let analyticsCardRadius: CGFloat = 20
    static let ctaRadius: CGFloat = 16
    static let rowRadius: CGFloat = 14
    static let chipRadius: CGFloat = 12
    static let badgeRadius: CGFloat = 8

    static let headerButtonSize: CGFloat = 38
    static let settingsBadgeSize: CGFloat = 32
    static let ctaHeight: CGFloat = 52
    static let radioRowHeight: CGFloat = 54
    static let symptomChipHeight: CGFloat = 46
    static let horizontalPadding: CGFloat = 20
}
