import Foundation

// MARK: - Plant health

/// How a plant is doing today. Drives the tag dots, filter chips, list pills and the art variant.
enum PlantHealth: String, CaseIterable, Identifiable, Codable, Sendable {
    case thriving
    case needsCare
    case recovering

    var id: String { rawValue }

    var title: String {
        switch self {
        case .thriving:
            return "Thriving"
        case .needsCare:
            return "Needs care"
        case .recovering:
            return "Recovering"
        }
    }

    /// Suffix used by the illustrated plant assets in `MyGardenArt.xcassets`.
    var artSuffix: String {
        switch self {
        case .thriving:
            return "healthy"
        case .needsCare:
            return "affected"
        case .recovering:
            return "recovering"
        }
    }
}

// MARK: - Plant kind

/// Plant species that have illustrated art. Raw values match the asset names.
enum GardenPlantKind: String, CaseIterable, Codable, Sendable {
    case moneyPlant
    case snakePlant
    case tulsi
    case tomato
    case peaceLily
    case aloeVera
    case fern
}

// MARK: - Scene point

/// A position in garden scene units. The illustrated garden is 100 units wide and 150 units tall.
struct ScenePoint: Hashable, Codable, Sendable {
    var xUnits: Double
    var yUnits: Double
}

// MARK: - Garden plant

/// One of the user's own plants, placed in a slot of the illustrated garden.
struct GardenPlant: Identifiable, Hashable, Codable, Sendable {
    let id: String
    var name: String
    var kind: GardenPlantKind
    var health: PlantHealth
    var spot: String
    /// Bottom-centre of the plant, where it meets the soil.
    var base: ScenePoint
    var scale: Double = 1
    /// Scene y of the tag's pointer, just above the leaves.
    var tagY: Double
    var isPotted = false
    /// Day of the recovery plan while the plant rests in the plant clinic.
    var clinicDay: Int?
    /// Spot / pose before the plant moved into the clinic (restored on recovery).
    var homeSpot: String?
    var homeBase: ScenePoint?
    var homeTagY: Double?
    var homeScale: Double?
    var homeIsPotted: Bool?
    /// The catalogue entry this plant was added from.
    var catalogID = ""
    /// Always daily — home tasks and the morning reminder use this cadence.
    var waterEveryDays = 1
    var lastWatered = Date.now
    /// Kept outdoors, on a terrace or balcony, where storms matter.
    var isOutdoors = false

    var isInClinic: Bool { clinicDay != nil }

    var artName: String {
        if kind == .peaceLily && (isPotted || isInClinic) {
            return "pot-peaceLily-\(health.artSuffix)"
        }
        if kind == .moneyPlant && isPotted && health == .thriving {
            return "plant-moneyPlant-pot"
        }
        return "plant-\(kind.rawValue)-\(health.artSuffix)"
    }

    /// Whole days until the next watering. Zero or less means it is due.
    /// Cadence is daily (`waterEveryDays` is always treated as at least 1).
    func daysUntilWatering(from now: Date = .now) -> Int {
        let calendar = Calendar.current
        let since = calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: lastWatered),
            to: calendar.startOfDay(for: now)
        ).day ?? 0
        return max(1, waterEveryDays) - since
    }

    /// True from the moment of watering until local midnight.
    func wasWateredToday(from now: Date = .now) -> Bool {
        Calendar.current.isDate(lastWatered, inSameDayAs: now)
    }

    var nextCare: String {
        if let day = clinicDay {
            return "Check-in today · day \(day) of 14"
        }
        if wasWateredToday() {
            return "Watered today · next tomorrow"
        }
        let days = daysUntilWatering()
        switch days {
        case ...0:
            return "Water today"
        case 1:
            return "Water tomorrow"
        default:
            return "Water in \(days) days"
        }
    }

    var tagSubtitle: String {
        if let day = clinicDay {
            return "In the clinic · day \(day)"
        }
        return health.title
    }

    var careSummary: String { "\(spot) · \(nextCare)" }

    var primaryActionTitle: String {
        switch health {
        case .thriving:
            return "Log care"
        case .needsCare:
            return "Water now"
        case .recovering:
            return "Do check-in"
        }
    }
}

// MARK: - Sample garden

extension GardenPlant {
    /// The five plants from the My Garden designs, used by previews.
    static let samples: [GardenPlant] = [
        GardenPlant(
            id: "money", name: "Money plant", kind: .moneyPlant, health: .thriving, spot: "Balcony",
            base: ScenePoint(xUnits: 32, yUnits: 61.5), scale: 0.85, tagY: 50.5, isPotted: true,
            isOutdoors: true
        ),
        GardenPlant(
            id: "snake", name: "Snake plant", kind: .snakePlant, health: .thriving, spot: "Bedroom",
            base: ScenePoint(xUnits: 22, yUnits: 83), tagY: 70.5, isOutdoors: false
        ),
        GardenPlant(
            id: "tulsi", name: "Tulsi", kind: .tulsi, health: .needsCare, spot: "Terrace",
            base: ScenePoint(xUnits: 70, yUnits: 83), tagY: 71.5, isOutdoors: true
        ),
        GardenPlant(
            id: "tomato", name: "Cherry tomato", kind: .tomato, health: .thriving, spot: "Terrace",
            base: ScenePoint(xUnits: 75, yUnits: 109), scale: 1.05, tagY: 95, isOutdoors: true
        ),
        GardenPlant(
            id: "aloe", name: "Aloe vera", kind: .aloeVera, health: .thriving, spot: "Living room",
            base: ScenePoint(xUnits: 42, yUnits: 59.5), scale: 0.9, tagY: 48, isPotted: true,
            isOutdoors: false
        ),
        GardenPlant(
            id: "lily", name: "Peace lily", kind: .peaceLily, health: .recovering, spot: "Plant clinic",
            base: ScenePoint(xUnits: 21, yUnits: 134.9), scale: 0.72, tagY: 125.5, isPotted: true, clinicDay: 6,
            isOutdoors: false
        )
    ]
}

// MARK: - Filters and modes

/// Which plants the garden is showing.
enum GardenFilter: Hashable, Sendable {
    case all
    case only(PlantHealth)

    func includes(_ health: PlantHealth) -> Bool {
        switch self {
        case .all:
            return true
        case .only(let wanted):
            return wanted == health
        }
    }
}

/// Garden illustration or a plain list.
enum GardenViewMode: String, CaseIterable, Identifiable, Sendable {
    case garden
    case list

    var id: String { rawValue }

    var title: String {
        self == .garden ? "Garden" : "List"
    }
}

/// A chip in the filter row.
struct GardenFilterChip: Identifiable, Hashable, Sendable {
    let id: String
    let filter: GardenFilter
    let title: String
    let health: PlantHealth?
    let accessibilityLabel: String
}

// MARK: - Compost corner

/// A fertiliser batch brewing at the compost corner.
struct GardenBrew: Hashable, Sendable {
    var name: String
    var status: String
    var tagPoint: ScenePoint

    static let bananaPeelTea = GardenBrew(
        name: "Banana peel tea",
        status: "Brewing · ready in 3 days",
        tagPoint: ScenePoint(xUnits: 76, yUnits: 124.5)
    )
}
