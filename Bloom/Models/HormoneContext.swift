import Foundation

enum HormoneContext: String, CaseIterable, Codable, Identifiable, Sendable {
    case naturalCycle
    case hormonalContraception
    case pregnancyPostpartum
    case perimenopause

    var id: String { rawValue }

    var supportsOvulationPrediction: Bool {
        self == .naturalCycle || self == .perimenopause
    }

    func localizedTitle(lang: AppLanguage) -> String {
        switch self {
        case .naturalCycle:
            return L10n.t("Natural cycle", fr: "Cycle naturel", lang: lang)
        case .hormonalContraception:
            return L10n.t("Hormonal contraception", fr: "Contraception hormonale", lang: lang)
        case .pregnancyPostpartum:
            return L10n.t("Pregnancy / postpartum", fr: "Grossesse / post-partum", lang: lang)
        case .perimenopause:
            return L10n.t("Perimenopause", fr: "Périménopause", lang: lang)
        }
    }
}
