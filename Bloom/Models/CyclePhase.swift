import SwiftUI

enum CyclePhase: String, CaseIterable, Codable, Identifiable, Sendable {
    case bleed
    case follicular
    case fertileWindow
    case luteal

    var id: String { rawValue }

    var displayName: String {
        localizedDisplayName(lang: .en)
    }

    func localizedDisplayName(lang: AppLanguage) -> String {
        switch self {
        case .bleed: return L10n.t("Bleed", fr: "Règles", lang: lang)
        case .follicular: return L10n.t("Follicular", fr: "Folliculaire", lang: lang)
        case .fertileWindow: return L10n.t("Predicted Fertile Window", fr: "Fenêtre de fertilité prévue", lang: lang)
        case .luteal: return L10n.t("Luteal", fr: "Lutéale", lang: lang)
        }
    }

    var shortName: String {
        localizedShortName(lang: .en)
    }

    func localizedShortName(lang: AppLanguage) -> String {
        switch self {
        case .bleed: return L10n.t("Bleed", fr: "Règles", lang: lang)
        case .follicular: return L10n.t("Follicular", fr: "Folliculaire", lang: lang)
        case .fertileWindow: return L10n.t("Fertile", fr: "Fertile", lang: lang)
        case .luteal: return L10n.t("Luteal", fr: "Lutéale", lang: lang)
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

    func localizedGuideDescription(lang: AppLanguage) -> String {
        switch self {
        case .bleed:
            return L10n.t(
                "Day 1 of your cycle starts on the first day of your period. The uterine lining sheds as hormone levels reset for a new cycle.",
                fr: "Le jour 1 de votre cycle débute au premier jour des règles. La muqueuse utérine se renouvelle tandis que les hormones redémarrent un nouveau cycle.",
                lang: lang
            )
        case .follicular:
            return L10n.t(
                "Following your period, estrogen rises as follicles mature in the ovaries and the uterine lining begins to thicken again.",
                fr: "Après les règles, les œstrogènes augmentent progressivement tandis que les follicules mûrissent et que la muqueuse utérine s’épaissit.",
                lang: lang
            )
        case .fertileWindow:
            return L10n.t(
                "The estimated 6–7 days leading up to and including ovulation when conception is most likely. Predictions are estimates, not contraception.",
                fr: "Les 6 à 7 jours estimés autour de l’ovulation où la fertilité est la plus élevée. Les prévisions sont indicatives et ne remplacent pas une contraception.",
                lang: lang
            )
        case .luteal:
            return L10n.t(
                "After ovulation, progesterone becomes dominant to support the uterine lining. If pregnancy does not occur, hormone levels drop before your next bleed.",
                fr: "Après l’ovulation, la progestérone devient dominante. S’il n’y a pas de grossesse, le taux hormonal redescend avant les prochaines règles.",
                lang: lang
            )
        }
    }
}
