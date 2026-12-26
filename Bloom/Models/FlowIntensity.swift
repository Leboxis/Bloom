import SwiftUI

enum FlowIntensity: String, CaseIterable, Codable, Identifiable, Sendable {
    case ratherNotSay
    case light
    case medium
    case mediumPlus
    case heavy
    case extraHeavy

    var id: String { rawValue }

    var title: String {
        localizedTitle(lang: .en)
    }

    func localizedTitle(lang: AppLanguage) -> String {
        switch self {
        case .ratherNotSay: return L10n.t("Rather not say", fr: "Je préfère ne pas dire", lang: lang)
        case .light: return L10n.t("Light", fr: "Léger", lang: lang)
        case .medium: return L10n.t("Medium", fr: "Moyen", lang: lang)
        case .mediumPlus: return L10n.t("Medium Plus", fr: "Moyen +", lang: lang)
        case .heavy: return L10n.t("Heavy", fr: "Abondant", lang: lang)
        case .extraHeavy: return L10n.t("Extra Heavy", fr: "Très abondant", lang: lang)
        }
    }

    /// 0 = question mark, 1 = 1 drop, 2 = 2 light drops, 3 = 2 dark drops, 4 = 3 pyramid, 5 = 3 dark pyramid
    var visualLevel: Int {
        switch self {
        case .ratherNotSay: return 0
        case .light: return 1
        case .medium: return 2
        case .mediumPlus: return 3
        case .heavy: return 4
        case .extraHeavy: return 5
        }
    }
}
