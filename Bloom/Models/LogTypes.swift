import Foundation

enum IntimacyProtection: String, CaseIterable, Codable, Identifiable, Sendable {
    case ratherNotSay
    case protected
    case unprotected

    var id: String { rawValue }

    var title: String {
        localizedTitle(lang: .en)
    }

    func localizedTitle(lang: AppLanguage) -> String {
        switch self {
        case .ratherNotSay: return L10n.t("Rather not say", fr: "Je préfère ne pas dire", lang: lang)
        case .protected: return L10n.t("Protected", fr: "Protégé", lang: lang)
        case .unprotected: return L10n.t("Unprotected", fr: "Non protégé", lang: lang)
        }
    }
}

enum CalendarVisualStyle: String, CaseIterable, Codable, Identifiable, Sendable {
    case bloomNative
    case editorialReference

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let rawValue = try container.decode(String.self)
        if rawValue == "BloomNative" {
            self = .bloomNative
        } else if let style = Self(rawValue: rawValue) {
            self = style
        } else {
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Unknown calendar visual style: \(rawValue)"
            )
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }

    var id: String { rawValue }

    var title: String {
        localizedTitle(lang: .en)
    }

    func localizedTitle(lang: AppLanguage) -> String {
        switch self {
        case .bloomNative: return L10n.t("Bloom Native", fr: "Bloom Natif", lang: lang)
        case .editorialReference: return L10n.t("Editorial Classic (FR)", fr: "Classique Éditorial (FR)", lang: lang)
        }
    }

    func localizedSubtitle(lang: AppLanguage) -> String {
        switch self {
        case .bloomNative:
            return L10n.t(
                "Warm paper, floating legend, dashed rings",
                fr: "Papier chaud, légende flottante, anneaux pointillés",
                lang: lang
            )
        case .editorialReference:
            return L10n.t(
                "Pure white, coral & teal, 16-dot ovulation",
                fr: "Blanc pur, corail & sarcelle, ovulation en 16 points",
                lang: lang
            )
        }
    }
}

enum AnalyticsTimeRange: String, CaseIterable, Identifiable, Sendable {
    case sixMonths = "Last 6 Months"
    case twelveMonths = "Last 12 Months"

    var id: String { rawValue }

    var monthCount: Int {
        switch self {
        case .sixMonths: return 6
        case .twelveMonths: return 12
        }
    }

    func localizedTitle(lang: AppLanguage) -> String {
        switch self {
        case .sixMonths: return L10n.t("Last 6 Months", fr: "6 derniers mois", lang: lang)
        case .twelveMonths: return L10n.t("Last 12 Months", fr: "12 derniers mois", lang: lang)
        }
    }
}
