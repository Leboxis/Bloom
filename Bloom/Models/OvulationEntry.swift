import Foundation

struct OvulationEntry: Codable, Equatable, Sendable {
    var method: OvulationMethod
    var loggedAt: Date
    var notes: String

    init(method: OvulationMethod, loggedAt: Date = Date(), notes: String = "") {
        self.method = method
        self.loggedAt = loggedAt
        self.notes = notes
    }
}
