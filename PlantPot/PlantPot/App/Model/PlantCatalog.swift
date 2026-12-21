import Foundation

/// A plant the app knows how to look after.
struct CatalogPlant: Identifiable, Hashable, Sendable {
    let id: String
    let kind: GardenPlantKind
    let name: String
    let reason: String
    let careTags: [String]
    let difficulty: String
    /// How well it suits a typical Chennai home, before goals and spaces are considered.
    let baseFit: Int
    let goals: Set<GrowGoal>
    let spaces: Set<GrowSpace>
    /// Shown as a suggestion in "Plants for you" and search.
    var isSuggested = true

    var artName: String {
        if kind == .moneyPlant {
            return "plant-moneyPlant-pot"
        }
        return "plant-\(kind.rawValue)-healthy"
    }

    /// Short care line for wishlist rows.
    var careLine: String { "\(careTags.first ?? "") · \(difficulty)" }
}

// MARK: - Catalogue

enum PlantCatalog {
    static let all: [CatalogPlant] = [
        CatalogPlant(
            id: "snake", kind: .snakePlant, name: "Snake plant",
            reason: "Cleans indoor air and shrugs off Chennai heat.",
            careTags: ["Low to bright light", "Water every 2 weeks"], difficulty: "Easiest", baseFit: 94,
            goals: [.air, .easy, .decor], spaces: [.indoor, .balcony, .terrace, .outdoor]
        ),
        CatalogPlant(
            id: "tulsi", kind: .tulsi, name: "Tulsi",
            reason: "Healing herb that loves balcony sun.",
            careTags: ["Full sun", "Water every 2 days"], difficulty: "Easy", baseFit: 91,
            goals: [.healing, .edible], spaces: [.balcony, .terrace, .outdoor]
        ),
        CatalogPlant(
            id: "tomato", kind: .tomato, name: "Cherry tomato",
            reason: "Fruits for months in warm weather.",
            careTags: ["Full sun", "Feeds on banana tea"], difficulty: "Medium", baseFit: 86,
            goals: [.edible], spaces: [.balcony, .terrace, .outdoor]
        ),
        CatalogPlant(
            id: "aloe", kind: .aloeVera, name: "Aloe vera",
            reason: "Soothing gel, needs almost no water.",
            careTags: ["Full sun", "Water weekly"], difficulty: "Easiest", baseFit: 84,
            goals: [.healing, .easy], spaces: [.indoor, .balcony, .terrace, .outdoor]
        ),
        CatalogPlant(
            id: "money", kind: .moneyPlant, name: "Money plant",
            reason: "Forgiving trailing leaves for shady corners.",
            careTags: ["Bright shade", "Water twice a week"], difficulty: "Easy", baseFit: 78,
            goals: [.air, .decor, .easy], spaces: [.indoor, .balcony]
        ),
        CatalogPlant(
            id: "lily", kind: .peaceLily, name: "Peace lily",
            reason: "White blooms that droop to tell you they’re thirsty.",
            careTags: ["Bright shade", "Water weekly"], difficulty: "Easy", baseFit: 80,
            goals: [.flower, .air, .decor], spaces: [.indoor, .balcony]
        ),
        CatalogPlant(
            id: "fern", kind: .fern, name: "Boston fern",
            reason: "Lush fronds for humid, shady corners.",
            careTags: ["Humid shade", "Keep soil moist"], difficulty: "Medium", baseFit: 76,
            goals: [.decor, .air], spaces: [.indoor, .balcony]
        ),
        CatalogPlant(
            id: "philodendron", kind: .moneyPlant, name: "Heartleaf plant",
            reason: "Heart-shaped leaves that trail happily indoors.",
            careTags: ["Bright shade", "Water weekly"], difficulty: "Easy", baseFit: 70,
            goals: [.decor, .air], spaces: [.indoor], isSuggested: false
        ),
        CatalogPlant(
            id: "arrowhead", kind: .fern, name: "Arrowhead plant",
            reason: "Arrow-shaped leaves that change as they grow.",
            careTags: ["Bright shade", "Water weekly"], difficulty: "Easy", baseFit: 68,
            goals: [.decor], spaces: [.indoor], isSuggested: false
        )
    ]

    static func plant(_ id: String) -> CatalogPlant? {
        all.first { $0.id == id }
            ?? PurposePlantLibrary.plantRecords.first { $0.id == id }.flatMap(synthesize(from:))
    }

    /// Popular plants for "Find it by name", filtered by a search query.
    static func search(_ query: String) -> [CatalogPlant] {
        let text = query.trimmingCharacters(in: .whitespaces).lowercased()
        let purposePlants = PurposePlantLibrary.plantRecords.compactMap(synthesize(from:))
        var byID: [String: CatalogPlant] = [:]
        for plant in all + purposePlants {
            byID[plant.id] = plant
        }
        let combined = byID.values.sorted { $0.name < $1.name }
        guard !text.isEmpty else {
            return combined.filter(\.isSuggested)
        }
        return combined.filter { $0.name.lowercased().contains(text) }
    }

    /// Suggestions ranked by goals, spaces and sun.
    static func recommendations(
        goals: Set<GrowGoal>, spaces: Set<GrowSpace>, sun: SunAmount, weather: WeatherSnapshot?
    ) -> [Recommendation] {
        let profile = RecommendationProfile(
            goals: goals, spaces: spaces, sun: sun, weekLowC: weather?.weekLow, weekHighC: weather?.weekHigh
        )
        return RecommendationEngine.getRecommendations(profile: profile).compactMap { ranked in
            guard let plant = plant(ranked.plant.id) ?? synthesize(from: ranked.plant) else {
                return nil
            }
            let fit = Int((ranked.score * 100).rounded())
            return Recommendation(
                plant: plant,
                fit: min(98, max(40, fit)),
                reason: ranked.reason,
                confidence: ranked.confidence,
                warnings: ranked.warnings,
                sources: ranked.sources
            )
        }
    }

    /// Builds a catalogue entry from engine seed when art mapping is missing.
    private static func synthesize(from record: PlantRecord) -> CatalogPlant? {
        let kind = GardenPlantKind.allCases.first { record.imageRef.contains($0.rawValue) } ?? .fern
        let goals = Set(GrowGoal.allCases.filter { (record.purposes[$0.rawValue] ?? 0) > 0 })
        let spaces = Set(GrowSpace.allCases.filter { record.spaces.contains($0.rawValue) })
        let difficulty = record.difficulty.isEmpty
            ? "Easy"
            : record.difficulty.prefix(1).uppercased() + record.difficulty.dropFirst()
        return CatalogPlant(
            id: record.id,
            kind: kind,
            name: record.commonName,
            reason: record.careSummary,
            careTags: [record.careSummary],
            difficulty: difficulty,
            baseFit: 70,
            goals: goals,
            spaces: spaces.isEmpty ? [.indoor, .balcony] : spaces,
            isSuggested: true
        )
    }
}

/// A suggested plant and how well it suits this user.
struct Recommendation: Identifiable, Hashable, Sendable {
    let plant: CatalogPlant
    let fit: Int
    var reason: String = ""
    var confidence: Double = 0.55
    var warnings: [String] = []
    var sources: [String] = ["plantpot-seed"]

    var id: String { plant.id }
}
