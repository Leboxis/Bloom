import Foundation

struct SymptomInsight: Equatable, Sendable {
    let symptom: SymptomType
    let phase: CyclePhase
    let count: Int
}
