import Foundation

enum AppLanguage: String, CaseIterable, Codable, Identifiable, Sendable {
    case fr = "Français"
    case frInclusive = "Français inclusif"
    case en = "English"

    var id: String { rawValue }

    var isFrench: Bool {
        self != .en
    }

    var locale: Locale {
        switch self {
        case .fr, .frInclusive: return Locale(identifier: "fr_FR")
        case .en: return Locale(identifier: "en_US")
        }
    }

    static func from(name: String) -> AppLanguage {
        if name == AppLanguage.frInclusive.rawValue {
            return .frInclusive
        }
        return name.lowercased().hasPrefix("fr") ? .fr : .en
    }
}

/// Lightweight, 100% on-device FR/EN translation helper driven by `CycleSettings.languageName`.
enum L10n {
    static func t(_ en: String, fr: String, lang: AppLanguage) -> String {
        lang.isFrench ? fr : en
    }

    static func formatDate(_ date: Date, format: String, lang: AppLanguage) -> String {
        let formatter = DateFormatter()
        formatter.locale = lang.locale
        formatter.dateFormat = format
        return formatter.string(from: date)
    }

    static func formatToday(_ date: Date, lang: AppLanguage) -> String {
        let format = lang.isFrench ? "EEEE d MMMM" : "EEEE, d MMMM"
        let text = formatDate(date, format: format, lang: lang)
        return lang.isFrench ? text.prefix(1).uppercased() + text.dropFirst() : text
    }

    static func formatFullDate(_ date: Date, lang: AppLanguage) -> String {
        let format = lang.isFrench ? "EEEE d MMMM yyyy" : "EEEE, d MMMM yyyy"
        let text = formatDate(date, format: format, lang: lang)
        return lang.isFrench ? text.prefix(1).uppercased() + text.dropFirst() : text
    }

    static func formatDayMonth(_ date: Date, lang: AppLanguage) -> String {
        formatDate(date, format: "d MMMM", lang: lang)
    }

    static func formatMonthYear(_ date: Date, lang: AppLanguage) -> String {
        let text = formatDate(date, format: "MMMM yyyy", lang: lang)
        return text.prefix(1).uppercased() + text.dropFirst()
    }

    static func formatShortMonthYear(_ date: Date, lang: AppLanguage) -> String {
        let text = formatDate(date, format: "MMM yyyy", lang: lang)
        return text.prefix(1).uppercased() + text.dropFirst()
    }

    static func weekdaySymbols(lang: AppLanguage) -> [String] {
        switch lang {
        case .fr, .frInclusive: return ["L", "M", "M", "J", "V", "S", "D"]
        case .en: return ["M", "T", "W", "T", "F", "S", "S"]
        }
    }
}
