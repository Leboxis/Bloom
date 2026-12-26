import Foundation

struct OvulationEvidence: Equatable, Sendable {
    let method: OvulationMethod
    let date: Date

    var isClinicalConfirmation: Bool {
        method.isClinicalConfirmation
    }
}
