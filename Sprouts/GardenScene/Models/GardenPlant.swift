import SwiftUI

/// The seven plant illustrations available in the garden.
enum PlantKind: String, CaseIterable, Identifiable {
    case moneyPlant, peaceLily, tulsi, snakePlant, aloeVera, fern, tomato

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .moneyPlant: return "Money Plant"
        case .peaceLily:  return "Peace Lily"
        case .tulsi:      return "Tulsi"
        case .snakePlant: return "Snake Plant"
        case .aloeVera:   return "Aloe Vera"
        case .fern:       return "Fern"
        case .tomato:     return "Tomato Plant"
        }
    }

    /// Degrees of idle sway (each species moves a little differently).
    var swayAmplitude: Double {
        switch self {
        case .moneyPlant: return 2.0
        case .peaceLily:  return 1.6
        case .tulsi:      return 1.8
        case .snakePlant: return 0.7
        case .aloeVera:   return 0.6
        case .fern:       return 2.4
        case .tomato:     return 1.3
        }
    }

    /// Seconds for one half-swing.
    var swayDuration: Double {
        switch self {
        case .moneyPlant: return 3.4
        case .peaceLily:  return 4.2
        case .tulsi:      return 2.9
        case .snakePlant: return 5.5
        case .aloeVera:   return 6.0
        case .fern:       return 3.1
        case .tomato:     return 3.8
        }
    }
}

/// One interactive plant placed in the scene. `position` is the soil contact point in scene units (100 × 150).
struct SceneGardenPlant: Identifiable, Equatable {
    let id: String
    let name: String
    let kind: PlantKind
    var status: PlantStatus
    var position: CGPoint
    var scale: CGFloat = 1
    var phase: Double = 0          // desynchronises the idle animation
    var bedID: String? = nil
    var potted: Bool = false
    var loopsGrowth: Bool = false  // plays the sprout → plant growth animation on a loop

    var accessibilityText: String { "\(name), \(status.title)" }
}
