import Foundation

// MARK: - Where a plant is kept

/// Where one plant lives. Decides its watering rhythm and its slot in the garden.
enum PlantPlacement: String, CaseIterable, Identifiable, Codable, Sendable {
    case indoors
    case window
    case balcony
    case terrace
    case outdoor
    case custom

    var id: String { rawValue }

    var title: String {
        switch self {
        case .indoors:
            return "Indoors"
        case .window:
            return "By a window"
        case .balcony:
            return "Balcony"
        case .terrace:
            return "Terrace"
        case .outdoor:
            return "Outdoor garden"
        case .custom:
            return "Somewhere else"
        }
    }

    var subtitle: String {
        switch self {
        case .indoors:
            return "Away from windows"
        case .window:
            return "Bright, near sunlight"
        case .balcony:
            return "Open or covered"
        case .terrace:
            return "Rooftop, open sky"
        case .outdoor:
            return "In the ground or beds"
        case .custom:
            return "Name your own spot"
        }
    }

    var symbol: String {
        switch self {
        case .indoors:
            return "house"
        case .window:
            return "square.split.2x2"
        case .balcony:
            return "building.columns"
        case .terrace:
            return "sun.horizon"
        case .outdoor:
            return "leaf"
        case .custom:
            return "mappin.and.ellipse"
        }
    }

    /// Tile background and icon colour, as 0xRRGGBB.
    var colors: (fill: UInt32, ink: UInt32) {
        switch self {
        case .indoors:
            return (0xE3ECD9, 0x3F6B35)
        case .window:
            return (0xF7E9BF, 0x6E4D0C)
        case .balcony:
            return (0xF3E3C9, 0x6E4A2C)
        case .terrace:
            return (0xF6DACE, 0x8E3F27)
        case .outdoor:
            return (0xE3EFD5, 0x2F5A24)
        case .custom:
            return (0xE6EEF0, 0x3F6672)
        }
    }

    /// Daily watering keeps Home tasks and the morning reminder in sync.
    var waterEveryDays: Int { 1 }

    /// Out in the open, so storms and heavy rain matter.
    var isExposed: Bool {
        self == .terrace || self == .outdoor || self == .balcony
    }

    func tip(city: String) -> String {
        switch self {
        case .indoors:
            return "Indoors: water every day, and check the top soil feels lightly moist."
        case .window:
            return "By a window: water every day and turn the pot weekly."
        case .balcony:
            return "On a balcony in \(city): water every day; give a little more on hot afternoons."
        case .terrace:
            return "On a terrace: water every day and give afternoon shade when it’s harsh."
        case .outdoor:
            return "Outdoors: water every day; reminders still adapt if rain or storms are due."
        case .custom:
            return "Water every day and we’ll learn from your check-ins."
        }
    }
}

// MARK: - Goals, spaces and sun

/// What the user would love to grow. Shapes suggestions.
enum GrowGoal: String, CaseIterable, Identifiable, Codable, Sendable {
    case air
    case edible
    case decor
    case flower
    case healing
    case easy

    var id: String { rawValue }

    var title: String {
        ["Cleaner air", "Food from my garden", "Beautiful greenery", "Flowers and colour",
         "Healing herbs", "Easy to look after"][Self.allCases.firstIndex(of: self) ?? 0]
    }

    var subtitle: String {
        let all = [
            "Plants that freshen the air indoors.",
            "Vegetables, herbs and fruit you can eat.",
            "Lush leaves for a calm, green home.",
            "Blooms that brighten every season.",
            "Tulsi, aloe and other useful plants.",
            "Forgiving plants for busy weeks."
        ]
        return all[Self.allCases.firstIndex(of: self) ?? 0]
    }

    var artName: String {
        ["plant-snakePlant-healthy", "plant-tomato-healthy", "plant-fern-healthy", "plant-peaceLily-healthy",
         "plant-tulsi-healthy", "plant-aloeVera-healthy"][Self.allCases.firstIndex(of: self) ?? 0]
    }

    /// A plant whose real photo stands for this goal (looked up in `PlantPhotoLibrary`).
    var photoName: String {
        let names = ["snake plant", "cherry tomato", "monstera", "hibiscus", "tulsi", "zz plant"]
        return names[Self.allCases.firstIndex(of: self) ?? 0]
    }

    var tint: UInt32 {
        [0xE3ECD9, 0xF6DACE, 0xE3EFD5, 0xFBE3D3, 0xEEE6F4, 0xF7E9BF][Self.allCases.firstIndex(of: self) ?? 0]
    }
}

/// The kinds of space a garden can have, chosen during setup.
enum GrowSpace: String, CaseIterable, Identifiable, Codable, Sendable {
    case indoor
    case outdoor
    case balcony
    case terrace

    var id: String { rawValue }

    var title: String {
        switch self {
        case .indoor:
            return "Indoors"
        case .outdoor:
            return "Outdoor garden"
        case .balcony:
            return "Balcony"
        case .terrace:
            return "Terrace"
        }
    }

    var subtitle: String {
        switch self {
        case .indoor:
            return "Living room, bedroom, kitchen"
        case .outdoor:
            return "Yard, ground beds, open spaces"
        case .balcony:
            return "Open or covered balconies"
        case .terrace:
            return "Rooftops with open sky"
        }
    }

    var placement: PlantPlacement {
        switch self {
        case .indoor:
            return .indoors
        case .outdoor:
            return .outdoor
        case .balcony:
            return .balcony
        case .terrace:
            return .terrace
        }
    }
}

enum SunAmount: String, CaseIterable, Identifiable, Codable, Sendable {
    case lots
    case partial = "some"
    case little
    case none

    var id: String { rawValue }

    var title: String {
        switch self {
        case .lots:
            return "6+ hours"
        case .partial:
            return "3 to 6 hours"
        case .little:
            return "Under 3 hours"
        case .none:
            return "No sunlight"
        }
    }

    var hint: String {
        switch self {
        case .lots:
            return "Full sun most of the day"
        case .partial:
            return "Bright with some shade"
        case .little:
            return "Shade or brief sun"
        case .none:
            return "No sunlight comes in the space"
        }
    }
}

// MARK: - Profile and settings

enum GardenerGender: String, CaseIterable, Identifiable, Codable, Sendable {
    case female
    case male

    var id: String { rawValue }

    var title: String {
        switch self {
        case .female: return "Woman"
        case .male: return "Man"
        }
    }

    /// Asset name for the illustrated gardener in the garden scene.
    var artName: String {
        switch self {
        case .female: return "garden-gardener-female"
        case .male: return "garden-gardener"
        }
    }
}

struct UserProfile: Codable, Equatable, Sendable {
    var name = ""
    var gardenerGender: GardenerGender = .female
    var email: String?
    var appleUserID: String?
    var city: String?
    var region: String?
    var latitude: Double?
    var longitude: Double?
    var joinedAt = Date.now

    var displayName: String { name.isEmpty ? "Gardener" : name }
    var cityName: String { city ?? "your area" }
}

struct CarePreferences: Codable, Equatable, Sendable {
    var haptics = true
    var gardenAnimations = true
    var weeklyDigest = false
    var usesCelsius = true
}

struct ReminderSettings: Codable, Equatable, Sendable {
    var dailyEnabled = true
    var hour = 8
    /// Optional so settings saved before minutes existed still load (nil means :00).
    var minute: Int?
    var watering = true
    var feeding = true
    var generalCare = false
    var recovery = true
    var weatherAlerts = true

    static let hourChoices = [7, 8, 18]

    static func label(forHour hour: Int, minute: Int = 0) -> String {
        let suffix = hour < 12 ? "am" : "pm"
        let shown = hour % 12 == 0 ? 12 : hour % 12
        return "\(shown):" + String(format: "%02d", minute) + " \(suffix)"
    }

    var summary: String {
        dailyEnabled ? "Daily at \(Self.label(forHour: hour, minute: minute ?? 0))" : "Off"
    }
}

/// Today's local weather, as far as care is concerned.
struct WeatherSnapshot: Codable, Equatable, Sendable {
    var temperature: Double
    var sunHours: Double
    var rainTomorrow: Bool
    var stormTonight: Bool
    /// Open-Meteo WMO code for the current hour. Nil on older cached snapshots.
    var weatherCode: Int?
    var updated = Date.now
    /// Coldest and warmest forecast temperature over the next 7 days (°C). Nil on older cached snapshots.
    var weekLow: Double?
    var weekHigh: Double?
}

// MARK: - Tasks

/// One thing to do today on the Home screen.
struct CareTask: Identifiable, Hashable, Codable, Sendable {
    enum Kind: Hashable, Codable, Sendable {
        case water(plantID: String)
        case checkIn(plantID: String)
        case fertiliser(batchID: UUID)
        case storm(plantIDs: [String])
    }

    let id: String
    let kind: Kind
    let title: String
    let subtitle: String
    /// Plant art for the row thumbnail, or nil to show a symbol tile.
    let artName: String?
    let symbol: String
}
