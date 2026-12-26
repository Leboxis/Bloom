import Foundation

enum TrackingGoal: String, CaseIterable, Codable, Identifiable, Sendable {
    case general
    case symptoms
    case conception

    var id: String { rawValue }

    func localizedTitle(lang: AppLanguage) -> String {
        switch self {
        case .general:
            return L10n.t("General tracking", fr: "Suivi général", lang: lang)
        case .symptoms:
            return L10n.t("Symptom tracking", fr: "Suivi des symptômes", lang: lang)
        case .conception:
            return L10n.t("Conception", fr: "Projet de conception", lang: lang)
        }
    }
}
