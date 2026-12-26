import Foundation

enum OvulationMethod: String, CaseIterable, Codable, Identifiable, Sendable {
    case lhTest
    case basalTemperature
    case cervicalMucus
    case wristTemperature
    case clinical

    var id: String { rawValue }

    var uncertaintyDays: Int {
        switch self {
        case .lhTest, .basalTemperature, .wristTemperature: 2
        case .cervicalMucus: 3
        case .clinical: 0
        }
    }

    var isClinicalConfirmation: Bool {
        self == .clinical
    }

    func localizedTitle(lang: AppLanguage) -> String {
        switch self {
        case .lhTest:
            return L10n.t("LH test", fr: "Test LH", lang: lang)
        case .basalTemperature:
            return L10n.t("Basal temperature", fr: "Température basale", lang: lang)
        case .cervicalMucus:
            return L10n.t("Cervical mucus", fr: "Glaire cervicale", lang: lang)
        case .wristTemperature:
            return L10n.t("Wrist temperature", fr: "Température au poignet", lang: lang)
        case .clinical:
            return L10n.t("Clinical confirmation", fr: "Confirmation clinique", lang: lang)
        }
    }
}
