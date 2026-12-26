import SwiftUI

enum CyclePhase: String, CaseIterable, Codable, Identifiable, Sendable {
    case bleed
    case follicular
    case fertileWindow
    case luteal

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .bleed: return "Bleed"
        case .follicular: return "Follicular"
        case .fertileWindow: return "Predicted Fertile Window"
        case .luteal: return "Luteal"
        }
    }

    var shortName: String {
        switch self {
        case .bleed: return "Bleed"
        case .follicular: return "Follicular"
        case .fertileWindow: return "Fertile"
        case .luteal: return "Luteal"
        }
    }

    var systemImage: String {
        switch self {
        case .bleed: return "drop.fill"
        case .follicular: return "leaf.fill"
        case .fertileWindow: return "sparkles"
        case .luteal: return "moon.fill"
        }
    }

    var accentColor: Color {
        switch self {
        case .bleed: return BloomColors.accentBleed
        case .follicular: return BloomColors.accentFertile
        case .fertileWindow: return BloomColors.accentIntimacy
        case .luteal: return BloomColors.accentLuteal
        }
    }

    var guideDescription: String {
        switch self {
        case .bleed:
            return "Day 1 of your cycle starts on the first day of your period. The uterine lining sheds as hormone levels reset for a new cycle."
        case .follicular:
            return "Following your period, estrogen rises as follicles mature in the ovaries and the uterine lining begins to thicken again."
        case .fertileWindow:
            return "The estimated 6â€“7 days leading up to and including ovulation when conception is most likely. Predictions are estimates, not contraception."
        case .luteal:
            return "After ovulation, progesterone becomes dominant to support the uterine lining. If pregnancy does not occur, hormone levels drop before your next bleed."
        }
    }
}
