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

    func symbolName(isNight: Bool) -> String {
        guard isNight else {
            return symbolName
        }
        switch self {
        case .sunny: return "moon.stars.fill"
        case .cloudy: return "cloud.moon.fill"
        default: return symbolName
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

// MARK: - House hit target

/// One continuous hit box over the whole cottage (chimney → porch).
///
/// A single region so one tap anywhere on the house steps inside — no gaps between
/// roof / wall / door patches.
enum GardenHouseHotspot {
    /// Centre of the cottage silhouette in garden scene units.
    static let center = ScenePoint(xUnits: 21, yUnits: 44)
    /// Wide enough for chimney + roof wing; tall enough for peak → porch.
    static let width: Double = 34
    static let height: Double = 42
}
