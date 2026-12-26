import Foundation

enum PredictionConfidence: Int, Comparable, Sendable {
    case low
    case medium
    case high

    static func < (lhs: PredictionConfidence, rhs: PredictionConfidence) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    func localizedTitle(lang: AppLanguage) -> String {
        switch self {
        case .low:
            return L10n.t("Wide range", fr: "Fourchette large", lang: lang)
        case .medium:
            return L10n.t("Medium range", fr: "Fourchette moyenne", lang: lang)
        case .high:
            return L10n.t("Refined range", fr: "Fourchette affinée", lang: lang)
        }
    }
}
