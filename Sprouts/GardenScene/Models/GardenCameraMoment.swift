import SwiftUI

/// Camera framing for the persistent garden stage behind onboarding.
/// Anchors are scene-unit focus points (100 × 150) expressed as UnitPoint fractions.
enum GardenCameraMoment: Equatable {
    case overview
    case cottage
    case beds
    case nursery
    case recovery
    case station
    case pond
    case sprout

    var scale: CGFloat {
        switch self {
        case .overview: return 1.0
        case .cottage: return 1.38
        case .beds: return 1.42
        case .nursery: return 1.58
        case .recovery: return 1.58
        case .station: return 1.52
        case .pond: return 1.48
        case .sprout: return 1.72
        }
    }

    /// Focus point in scene units.
    var focus: CGPoint {
        switch self {
        case .overview: return CGPoint(x: 50, y: 78)
        case .cottage: return CGPoint(x: 31, y: 38)
        case .beds: return CGPoint(x: 50, y: 95)
        case .nursery: return CGPoint(x: 73, y: 108)
        case .recovery: return CGPoint(x: 27, y: 108)
        case .station: return CGPoint(x: 78, y: 136)
        case .pond: return CGPoint(x: 35, y: 132)
        case .sprout: return CGPoint(x: 73, y: 108)
        }
    }

    var anchor: UnitPoint {
        UnitPoint(x: focus.x / GardenLayout.sceneWidth, y: focus.y / GardenLayout.sceneHeight)
    }

    static func moment(for step: OnboardingStep, featurePage: Int) -> GardenCameraMoment {
        switch step {
        case .welcome: return .overview
        case .name: return .sprout
        case .features:
            switch featurePage {
            case 0: return .beds
            case 1: return .recovery
            default: return .station
            }
        case .location: return .pond
        case .proceed: return .cottage
        case .space: return .beds
        case .purpose: return .cottage
        case .recommended: return .beds
        case .onboardChoice: return .nursery
        case .identified: return .sprout
        case .find: return .nursery
        case .keep: return .cottage
        }
    }
}
