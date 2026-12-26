import Foundation

struct UserPreferences: Codable, Equatable, Sendable {
    var hormoneContext: HormoneContext
    var trackingGoal: TrackingGoal
    var neutralLanguageEnabled: Bool
    var wellnessSuggestionsEnabled: Bool
    var prospectiveSymptomTrackingEnabled: Bool
    var prospectiveSymptomTrackingStartDate: Date?
    var healthKitImportEnabled: Bool

    init(
        hormoneContext: HormoneContext,
        trackingGoal: TrackingGoal,
        neutralLanguageEnabled: Bool,
        wellnessSuggestionsEnabled: Bool,
        prospectiveSymptomTrackingEnabled: Bool,
        prospectiveSymptomTrackingStartDate: Date? = nil,
        healthKitImportEnabled: Bool
    ) {
        self.hormoneContext = hormoneContext
        self.trackingGoal = trackingGoal
        self.neutralLanguageEnabled = neutralLanguageEnabled
        self.wellnessSuggestionsEnabled = wellnessSuggestionsEnabled
        self.prospectiveSymptomTrackingEnabled = prospectiveSymptomTrackingEnabled
        self.prospectiveSymptomTrackingStartDate = prospectiveSymptomTrackingStartDate
        self.healthKitImportEnabled = healthKitImportEnabled
    }

    static let `default` = UserPreferences(
        hormoneContext: .naturalCycle,
        trackingGoal: .general,
        neutralLanguageEnabled: false,
        wellnessSuggestionsEnabled: true,
        prospectiveSymptomTrackingEnabled: false,
        healthKitImportEnabled: false
    )
}
