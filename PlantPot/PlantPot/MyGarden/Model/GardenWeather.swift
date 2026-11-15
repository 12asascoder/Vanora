import Foundation

// MARK: - Weather mood

/// How the outdoor garden illustration should look right now.
///
/// Mapped from Open-Meteo WMO weather codes, with a storm override when thunder is expected.
enum GardenWeatherMood: String, CaseIterable, Identifiable, Codable, Sendable {
    case sunny
    case cloudy
    case rainy
    case stormy

    var id: String { rawValue }

    var title: String {
        switch self {
        case .sunny: return "Sunny"
        case .cloudy: return "Cloudy"
        case .rainy: return "Rainy"
        case .stormy: return "Stormy"
        }
    }

    var symbolName: String {
        switch self {
        case .sunny: return "sun.max.fill"
        case .cloudy: return "cloud.fill"
        case .rainy: return "cloud.rain.fill"
        case .stormy: return "cloud.bolt.rain.fill"
        }
    }

    /// Builds a mood from the live weather code, falling back to sun / rain flags for older caches.
    static func from(
        code: Int?,
        stormTonight: Bool,
        sunHours: Double,
        rainTomorrow: Bool
    ) -> GardenWeatherMood {
        // Current WMO code is the source of truth for the outdoor scene.
        if let code {
            return from(code: code)
        }
        if stormTonight {
            return .stormy
        }
        if rainTomorrow {
            return .rainy
        }
        if sunHours >= 6 {
            return .sunny
        }
        return .cloudy
    }

    /// Open-Meteo / WMO weather interpretation codes.
    static func from(code: Int) -> GardenWeatherMood {
        switch code {
        case 0, 1:
            return .sunny
        case 2, 3, 45, 48:
            return .cloudy
        case 51...67, 71...77, 80...82, 85, 86:
            return .rainy
        case 95...99:
            return .stormy
        default:
            return code >= 50 ? .rainy : .cloudy
        }
    }
}

extension WeatherSnapshot {
    /// Mood used by the My Garden outdoor scene.
    var gardenMood: GardenWeatherMood {
        GardenWeatherMood.from(
            code: weatherCode,
            stormTonight: stormTonight,
            sunHours: sunHours,
            rainTomorrow: rainTomorrow
        )
    }
}

// MARK: - Garden space

/// Outdoor yard vs inside the cottage.
enum GardenSpace: Equatable, Sendable {
    case outdoor
    /// Brief zoom / flare while the camera “steps through” the door.
    case steppingInside
    case indoor
}

// MARK: - House hit targets

/// One axis-aligned patch over the illustrated cottage.
struct GardenHousePart: Identifiable, Sendable {
    let id: String
    /// Centre of the patch in garden scene units.
    let center: ScenePoint
    let width: Double
    let height: Double
}

/// Hit targets that together cover the cottage (roof, chimney, walls, door, porch).
///
/// Split into parts so taps on any visible piece of the house step inside, without one
/// giant rectangle stealing taps from the path and nearby beds.
enum GardenHouseHotspot {
    static let parts: [GardenHousePart] = [
        GardenHousePart(id: "chimney", center: ScenePoint(xUnits: 14, yUnits: 32), width: 10, height: 12),
        GardenHousePart(id: "roof-peak", center: ScenePoint(xUnits: 18, yUnits: 36), width: 16, height: 12),
        GardenHousePart(id: "roof-main", center: ScenePoint(xUnits: 22, yUnits: 42), width: 24, height: 14),
        GardenHousePart(id: "walls", center: ScenePoint(xUnits: 19, yUnits: 50), width: 22, height: 14),
        GardenHousePart(id: "door", center: ScenePoint(xUnits: 16, yUnits: 55), width: 12, height: 12),
        GardenHousePart(id: "porch", center: ScenePoint(xUnits: 22, yUnits: 57), width: 14, height: 10),
        GardenHousePart(id: "wing", center: ScenePoint(xUnits: 28, yUnits: 48), width: 12, height: 16)
    ]
}
