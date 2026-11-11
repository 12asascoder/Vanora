import Foundation

/// A plant the app knows how to look after.
struct CatalogPlant: Identifiable, Hashable, Sendable {
    let id: String
    let kind: GardenPlantKind
    let name: String
    let latinName: String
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
            id: "snake", kind: .snakePlant, name: "Snake plant", latinName: "Dracaena trifasciata",
            reason: "Cleans indoor air and shrugs off Chennai heat.",
            careTags: ["Low to bright light", "Water every 2 weeks"], difficulty: "Easiest", baseFit: 94,
            goals: [.air, .easy, .decor], spaces: [.indoor, .balcony, .terrace, .outdoor]
        ),
        CatalogPlant(
            id: "tulsi", kind: .tulsi, name: "Tulsi", latinName: "Ocimum tenuiflorum",
            reason: "Healing herb that loves balcony sun.",
            careTags: ["Full sun", "Water every 2 days"], difficulty: "Easy", baseFit: 91,
            goals: [.healing, .edible], spaces: [.balcony, .terrace, .outdoor]
        ),
        CatalogPlant(
            id: "tomato", kind: .tomato, name: "Cherry tomato", latinName: "Solanum lycopersicum",
            reason: "Fruits for months in warm weather.",
            careTags: ["Full sun", "Feeds on banana tea"], difficulty: "Medium", baseFit: 86,
            goals: [.edible], spaces: [.balcony, .terrace, .outdoor]
        ),
        CatalogPlant(
            id: "aloe", kind: .aloeVera, name: "Aloe vera", latinName: "Aloe barbadensis",
            reason: "Soothing gel, needs almost no water.",
            careTags: ["Full sun", "Water weekly"], difficulty: "Easiest", baseFit: 84,
            goals: [.healing, .easy], spaces: [.indoor, .balcony, .terrace, .outdoor]
        ),
        CatalogPlant(
            id: "money", kind: .moneyPlant, name: "Money plant", latinName: "Epipremnum aureum",
            reason: "Forgiving trailing leaves for shady corners.",
            careTags: ["Bright shade", "Water twice a week"], difficulty: "Easy", baseFit: 78,
            goals: [.air, .decor, .easy], spaces: [.indoor, .balcony]
        ),
        CatalogPlant(
            id: "lily", kind: .peaceLily, name: "Peace lily", latinName: "Spathiphyllum wallisii",
            reason: "White blooms that droop to tell you they’re thirsty.",
            careTags: ["Bright shade", "Water weekly"], difficulty: "Easy", baseFit: 80,
            goals: [.flower, .air, .decor], spaces: [.indoor, .balcony]
        ),
        CatalogPlant(
            id: "fern", kind: .fern, name: "Boston fern", latinName: "Nephrolepis exaltata",
            reason: "Lush fronds for humid, shady corners.",
            careTags: ["Humid shade", "Keep soil moist"], difficulty: "Medium", baseFit: 76,
            goals: [.decor, .air], spaces: [.indoor, .balcony]
        ),
        CatalogPlant(
            id: "philodendron", kind: .moneyPlant, name: "Heartleaf philodendron",
            latinName: "Philodendron hederaceum", reason: "Heart-shaped leaves that trail happily indoors.",
            careTags: ["Bright shade", "Water weekly"], difficulty: "Easy", baseFit: 70,
            goals: [.decor, .air], spaces: [.indoor], isSuggested: false
        ),
        CatalogPlant(
            id: "arrowhead", kind: .fern, name: "Arrowhead plant", latinName: "Syngonium podophyllum",
            reason: "Arrow-shaped leaves that change as they grow.",
            careTags: ["Bright shade", "Water weekly"], difficulty: "Easy", baseFit: 68,
            goals: [.decor], spaces: [.indoor], isSuggested: false
        )
    ]

    static func plant(_ id: String) -> CatalogPlant? {
        all.first { $0.id == id }
    }

    /// Popular plants for "Find it by name", filtered by a search query.
    static func search(_ query: String) -> [CatalogPlant] {
        let text = query.trimmingCharacters(in: .whitespaces).lowercased()
        guard !text.isEmpty else {
            return all.filter(\.isSuggested)
        }
        return all.filter { $0.name.lowercased().contains(text) || $0.latinName.lowercased().contains(text) }
    }

    /// Suggestions ranked by goals, spaces and sun.
    static func recommendations(goals: Set<GrowGoal>, spaces: Set<GrowSpace>, sun: SunAmount) -> [Recommendation] {
        all.filter(\.isSuggested)
            .map { plant in
                var fit = plant.baseFit
                fit += plant.goals.intersection(goals).isEmpty ? -8 : 3
                fit += plant.spaces.intersection(spaces).isEmpty ? -12 : 0
                if sun == .little && plant.careTags.contains("Full sun") {
                    fit -= 10
                }
                return Recommendation(plant: plant, fit: min(98, max(40, fit)))
            }
            .sorted { $0.fit > $1.fit }
            .prefix(5)
            .map { $0 }
    }
}

/// A suggested plant and how well it suits this user.
struct Recommendation: Identifiable, Hashable, Sendable {
    let plant: CatalogPlant
    let fit: Int

    var id: String { plant.id }
}
