import Foundation

struct PeriodEntry: Codable, Equatable, Sendable {
    var flow: FlowIntensity
    var notes: String
    var loggedAt: Date

    init(flow: FlowIntensity, notes: String = "", loggedAt: Date = Date()) {
        self.flow = flow
        self.notes = notes
        self.loggedAt = loggedAt
    }
}

struct IntimacyEntry: Codable, Equatable, Sendable {
    var protection: IntimacyProtection
    var experiencedPain: Bool
    var notes: String
    var loggedAt: Date

    init(
        protection: IntimacyProtection,
        experiencedPain: Bool = false,
        notes: String = "",
        loggedAt: Date = Date()
    ) {
        self.protection = protection
        self.experiencedPain = experiencedPain
        self.notes = notes
        self.loggedAt = loggedAt
    }
}

struct SymptomEntry: Codable, Equatable, Sendable {
    var symptoms: [SymptomType]
    var notes: String
    var loggedAt: Date

    init(symptoms: [SymptomType], notes: String = "", loggedAt: Date = Date()) {
        self.symptoms = symptoms
        self.notes = notes
        self.loggedAt = loggedAt
    }
}

struct NoteEntry: Codable, Equatable, Identifiable, Sendable {
    var id: UUID
    var text: String
    var loggedAt: Date

    init(id: UUID = UUID(), text: String, loggedAt: Date = Date()) {
        self.id = id
        self.text = text
        self.loggedAt = loggedAt
    }
}

struct DayRecord: Codable, Equatable, Identifiable, Sendable {
    /// Canonical `yyyy-MM-dd` key in local calendar
    var id: String
    var period: PeriodEntry?
    var intimacy: IntimacyEntry?
    var symptoms: SymptomEntry?
    var ovulation: OvulationEntry?
    var notes: [NoteEntry]

    init(
        id: String,
        period: PeriodEntry? = nil,
        intimacy: IntimacyEntry? = nil,
        symptoms: SymptomEntry? = nil,
        ovulation: OvulationEntry? = nil,
        notes: [NoteEntry] = []
    ) {
        self.id = id
        self.period = period
        self.intimacy = intimacy
        self.symptoms = symptoms
        self.ovulation = ovulation
        self.notes = notes
    }

    var hasAnyLog: Bool {
        period != nil || intimacy != nil || symptoms != nil || ovulation != nil || !notes.isEmpty
    }

    var hasNonPeriodLog: Bool {
        intimacy != nil || symptoms != nil || ovulation != nil || !notes.isEmpty
    }
}

struct CycleSettings: Codable, Equatable, Sendable {
    var lastPeriodStartDate: Date
    var periodDuration: Int
    var cycleLength: Int
    var isDarkMode: Bool
    var hapticsEnabled: Bool
    var faceIDEnabled: Bool
    var calendarStyle: CalendarVisualStyle
    var languageName: String
    var activeProfileName: String

    static func defaultSettings(calendar: Calendar = .current) -> CycleSettings {
        // Default: 11 December of the current year if in Dec, otherwise 15 days before today
        let today = calendar.startOfDay(for: Date())
        let start = calendar.date(byAdding: .day, value: -15, to: today) ?? today
        return CycleSettings(
            lastPeriodStartDate: start,
            periodDuration: 6,
            cycleLength: 30,
            isDarkMode: false,
            hapticsEnabled: true,
            faceIDEnabled: true,
            calendarStyle: .bloomNative,
            languageName: "Français",
            activeProfileName: "Personnel"
        )
    }
}

struct BloomPersistencePayload: Codable, Sendable {
    var settings: CycleSettings
    var records: [String: DayRecord]
    var trackingStartDate: Date
    var preferences: UserPreferences? = nil
}
