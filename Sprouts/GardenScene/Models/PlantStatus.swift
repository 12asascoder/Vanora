import SwiftUI

/// Health state of a plant. Drives colour, posture and idle motion of the illustration.
enum PlantStatus: String, CaseIterable, Identifiable {
    case healthy
    case affected
    case recovering

    var id: String { rawValue }

    var title: String {
        switch self {
        case .healthy:    return "Thriving"
        case .affected:   return "Needs care"
        case .recovering: return "Recovering"
        }
    }

    var dotColor: Color {
        switch self {
        case .healthy:    return Color(hex: 0x6BA84F)
        case .affected:   return Color(hex: 0xD9A93A)
        case .recovering: return Color(hex: 0x9CCB6A)
        }
    }

    /// Multiplier on idle sway: wilted plants barely move.
    var swayFactor: Double {
        switch self {
        case .healthy:    return 1.0
        case .affected:   return 0.4
        case .recovering: return 0.85
        }
    }

    /// Leaf length multiplier (wilted leaves look shorter and limp).
    var leafLengthFactor: CGFloat {
        switch self {
        case .healthy:    return 1.0
        case .affected:   return 0.86
        case .recovering: return 0.96
        }
    }
}
