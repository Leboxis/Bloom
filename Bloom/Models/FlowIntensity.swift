import SwiftUI

enum FlowIntensity: String, CaseIterable, Codable, Identifiable, Sendable {
    case ratherNotSay
    case light
    case medium
    case mediumPlus
    case heavy
    case extraHeavy

    var id: String { rawValue }

    var title: String {
        switch self {
        case .ratherNotSay: return "Rather not say"
        case .light: return "Light"
        case .medium: return "Medium"
        case .mediumPlus: return "Medium Plus"
        case .heavy: return "Heavy"
        case .extraHeavy: return "Extra Heavy"
        }
    }

    /// 0 = question mark, 1 = 1 drop, 2 = 2 light drops, 3 = 2 dark drops, 4 = 3 pyramid, 5 = 3 dark pyramid
    var visualLevel: Int {
        switch self {
        case .ratherNotSay: return 0
        case .light: return 1
        case .medium: return 2
        case .mediumPlus: return 3
        case .heavy: return 4
        case .extraHeavy: return 5
        }
    }
}
