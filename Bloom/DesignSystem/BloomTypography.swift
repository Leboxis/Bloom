import SwiftUI

enum BloomTypography {
    static let heroPhase = AppTheme.Typography.heroTitle
    static let sheetTitle = AppTheme.Typography.sheetTitle
    static let analyticsTitle = AppTheme.Typography.screenTitle
    static let screenHeader = AppTheme.Typography.screenTitle
    static let modalHeader = AppTheme.Typography.sectionTitle
    static let monthTitle = AppTheme.Typography.sectionTitle
    static let sectionTitle = AppTheme.Typography.sectionTitle
    static let navTitle = AppTheme.Typography.headline
    static let bodyLarge = AppTheme.Typography.bodyLarge
    static let bodyMedium = AppTheme.Typography.bodyMedium
    static let bodySmall = AppTheme.Typography.bodySmall
    static let caption = AppTheme.Typography.caption
    static let micro = AppTheme.Typography.micro
    static let overline = AppTheme.Typography.overline

    static let donutNumber = AppTheme.Typography.heroNumber
    static let kpiLarge = AppTheme.Typography.kpiNumber
    static let kpiMedium = AppTheme.Typography.sectionTitle
}

enum BloomGeometry {
    static let heroRadius: CGFloat = AppTheme.Radii.hero
    static let cardRadius: CGFloat = AppTheme.Radii.card
    static let analyticsCardRadius: CGFloat = AppTheme.Radii.card
    static let ctaRadius: CGFloat = AppTheme.Radii.control
    static let rowRadius: CGFloat = AppTheme.Radii.control
    static let chipRadius: CGFloat = AppTheme.Radii.chip
    static let badgeRadius: CGFloat = AppTheme.Radii.badge

    static let headerButtonSize: CGFloat = 40
    static let settingsBadgeSize: CGFloat = 34
    static let ctaHeight: CGFloat = 54
    static let radioRowHeight: CGFloat = 56
    static let symptomChipHeight: CGFloat = 46
    static let horizontalPadding: CGFloat = 20
}
