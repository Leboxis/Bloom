import Foundation

enum IntimacyProtection: String, CaseIterable, Codable, Identifiable, Sendable {
    case ratherNotSay
    case protected
    case unprotected

    var id: String { rawValue }

    var title: String {
        switch self {
        case .ratherNotSay: return "Rather not say"
        case .protected: return "Protected"
        case .unprotected: return "Unprotected"
        }
    }
}

enum SymptomType: String, CaseIterable, Codable, Identifiable, Sendable {
    case acne = "Acne"
    case bloating = "Bloating"
    case breastTenderness = "Breast tenderness"
    case constipation = "Constipation"
    case cramps = "Cramps"
    case cravings = "Cravings"
    case diarrhea = "Diarrhea"
    case disruptedSleep = "Disrupted sleep"
    case feelingLow = "Feeling low"
    case headache = "Headache"
    case lowEnergy = "Low energy/fatigue"
    case lowerBackPain = "Lower back pain"
    case nausea = "Nausea"
    case spotting = "Spotting"
    case waterRetention = "Water retention"
    case other = "Other"

    var id: String { rawValue }
}

enum CalendarVisualStyle: String, CaseIterable, Codable, Identifiable, Sendable {
    case BloomNative
    case editorialReference

    var id: String { rawValue }

    var title: String {
        switch self {
        case .BloomNative: return "Bloom Native"
        case .editorialReference: return "Editorial Classic (FR)"
        }
    }

    var subtitle: String {
        switch self {
        case .BloomNative: return "Warm paper, floating legend, dashed rings"
        case .editorialReference: return "Pure white, coral & teal, 16-dot ovulation"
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
}
