import Foundation

// MARK: - Sprout purpose DB models

struct PurposeSuggestion: Codable, Hashable, Sendable {
    var purpose: String
    var placement: String?
    var basis: String
    var sourceURL: String?
    var note: String?
}

struct PurposePlant: Codable, Identifiable, Hashable, Sendable {
    var id: String
    var name: String
    var suggestions: [PurposeSuggestion]
}

/// On-device Sprout purpose → plant database (`purpose_plants.json`).
enum PurposePlantLibrary {
    private static let plants: [PurposePlant] = {
        if let url = Bundle.main.url(forResource: "purpose_plants", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode([PurposePlant].self, from: data) {
            return decoded
        }
        return []
    }()

    private static let byID: [String: PurposePlant] = {
        Dictionary(uniqueKeysWithValues: plants.map { ($0.id, $0) })
    }()

    private static let byName: [String: PurposePlant] = {
        var map: [String: PurposePlant] = [:]
        for plant in plants {
            map[normalized(plant.name)] = plant
        }
        return map
    }()

    static var all: [PurposePlant] { plants }
    static var plantCount: Int { plants.count }
    static var suggestionCount: Int { plants.reduce(0) { $0 + $1.suggestions.count } }

    /// Plant records shaped for `RecommendationEngine`.
    static let plantRecords: [PlantRecord] = plants.map { makeRecord(from: $0) }

    static func plant(id: String) -> PurposePlant? {
        byID[id]
    }

    static func plant(named raw: String) -> PurposePlant? {
        byName[normalized(raw)]
    }

    /// Source labels for a ranked recommendation (purpose feature provenance).
    static func sources(forPlantID id: String, goals: Set<GrowGoal>) -> [String] {
        guard let plant = byID[id] else {
            return ["sprout-purpose"]
        }
        var labels: [String] = ["sprout-purpose"]
        let wanted = Set(goals.map(\.purposeKey))
        for suggestion in plant.suggestions {
            guard wanted.isEmpty || wanted.contains(suggestion.purpose) else {
                continue
            }
            if suggestion.basis == "providedSource" {
                labels.append("sourced")
            }
            if let url = suggestion.sourceURL?.trimmingCharacters(in: .whitespacesAndNewlines),
               url.isEmpty == false {
                labels.append(shortHost(url))
            }
        }
        var seen = Set<String>()
        return labels.filter { seen.insert($0).inserted }.prefix(4).map { $0 }
    }

    static func reason(forPlantID id: String, goals: Set<GrowGoal>) -> String? {
        guard let plant = byID[id] else {
            return nil
        }
        let matches = plant.suggestions.filter { suggestion in
            guard let goal = GrowGoal.fromPurposeKey(suggestion.purpose) else {
                return false
            }
            return goals.isEmpty || goals.contains(goal)
        }
        guard let best = matches.max(by: { lhs, rhs in
            score(for: lhs) < score(for: rhs)
        }) else {
            return nil
        }
        guard let goal = GrowGoal.fromPurposeKey(best.purpose) else {
            return nil
        }
        if let place = best.placement, place.isEmpty == false {
            return "Great for \(goal.title.lowercased()) \(placementPhrase(place))."
        }
        return "Great for \(goal.title.lowercased())."
    }

    // MARK: - Mapping

    fileprivate static func makeRecord(from plant: PurposePlant) -> PlantRecord {
        var purposes: [String: Double] = [:]
        var spaces = Set<String>()
        var indoor = false
        var outdoor = false

        for suggestion in plant.suggestions {
            if let goal = GrowGoal.fromPurposeKey(suggestion.purpose) {
                purposes[goal.rawValue] = max(purposes[goal.rawValue] ?? 0, score(for: suggestion))
            }
            for space in GrowSpace.fromPlacementKey(suggestion.placement) {
                spaces.insert(space.rawValue)
                switch space {
                case .indoor:
                    indoor = true
                case .outdoor, .balcony, .terrace:
                    outdoor = true
                }
            }
        }

        if spaces.isEmpty {
            spaces = ["indoor", "balcony"]
            indoor = true
            outdoor = true
        }

        let easy = (purposes[GrowGoal.easy.rawValue] ?? 0) >= 0.8
        let edible = (purposes[GrowGoal.edible.rawValue] ?? 0) > 0
        return PlantRecord(
            id: plant.id,
            commonName: plant.name,
            botanicalName: "",
            imageRef: imageRef(for: plant),
            lightMinHours: indoor && outdoor == false ? 0 : 2,
            lightMaxHours: outdoor && indoor == false ? 10 : 8,
            waterNeeds: edible ? "medium" : "low",
            humidity: "medium",
            tempMinC: 15,
            tempMaxC: 35,
            indoorOk: indoor || spaces.contains(GrowSpace.indoor.rawValue),
            outdoorOk: outdoor
                || spaces.contains(GrowSpace.balcony.rawValue)
                || spaces.contains(GrowSpace.outdoor.rawValue)
                || spaces.contains(GrowSpace.terrace.rawValue),
            matureSizeCm: 60,
            growthRate: "medium",
            purposes: purposes,
            spaces: spaces.sorted(),
            difficulty: easy ? "easiest" : (edible ? "medium" : "easy"),
            toxicToPets: false,
            climateZones: ["tropical", "subtropical", "temperate"],
            careSummary: careSummary(purposes: purposes, spaces: spaces)
        )
    }

    private static func score(for suggestion: PurposeSuggestion) -> Double {
        suggestion.basis == "providedSource" ? 1.0 : 0.85
    }

    private static func careSummary(purposes: [String: Double], spaces: Set<String>) -> String {
        let goalBits = GrowGoal.allCases
            .filter { (purposes[$0.rawValue] ?? 0) > 0 }
            .prefix(2)
            .map { $0.title.lowercased() }
        let spaceBits = spaces.prefix(2).joined(separator: " · ")
        if goalBits.isEmpty {
            return spaceBits.isEmpty ? "Suggested from the purpose plant database." : "Fits \(spaceBits)."
        }
        let goals = goalBits.joined(separator: " and ")
        if spaceBits.isEmpty {
            return "Good for \(goals)."
        }
        return "Good for \(goals). Fits \(spaceBits)."
    }

    private static func imageRef(for plant: PurposePlant) -> String {
        let name = plant.name.lowercased()
        let namedArts: [(needle: String, art: String)] = [
            ("snake", "plant-snakePlant-healthy"),
            ("tulsi", "plant-tulsi-healthy"),
            ("holy basil", "plant-tulsi-healthy"),
            ("tomato", "plant-tomato-healthy"),
            ("aloe", "plant-aloeVera-healthy"),
            ("peace lily", "plant-peaceLily-healthy"),
            ("money", "plant-moneyPlant-pot"),
            ("pothos", "plant-moneyPlant-pot"),
            ("fern", "plant-fern-healthy")
        ]
        if let hit = namedArts.first(where: { name.contains($0.needle) }) {
            return hit.art
        }
        let purposeArts: [String: String] = [
            "foodFromMyGarden": "plant-tomato-healthy",
            "healingHerbs": "plant-tulsi-healthy",
            "flowersAndColour": "plant-peaceLily-healthy",
            "cleanerAir": "plant-snakePlant-healthy"
        ]
        for suggestion in plant.suggestions {
            if let art = purposeArts[suggestion.purpose] {
                return art
            }
        }
        return "plant-fern-healthy"
    }

    private static let placementPhrases: [String: String] = [
        "balcony": "on a balcony",
        "windowsill": "on a windowsill",
        "tabletopOrShelf": "on a tabletop or shelf",
        "indoorCorners": "in an indoor corner",
        "outdoorSpaces": "outdoors",
        "smallContainers": "in a small container",
        "coolRoom": "in a cool room",
        "studyRoom": "in a study",
        "livingRoom": "in the living room",
        "hanging": "in a hanging spot",
        "kitchen": "in the kitchen",
        "office": "in an office",
        "bedroom": "in a bedroom",
        "bathroom": "in a bathroom",
        "indoor": "indoors"
    ]

    private static func placementPhrase(_ key: String) -> String {
        placementPhrases[key] ?? "in your space"
    }

    private static func shortHost(_ url: String) -> String {
        guard let host = URL(string: url)?.host else {
            return "sourced"
        }
        return host.replacingOccurrences(of: "www.", with: "")
    }

    static func normalized(_ text: String) -> String {
        text.lowercased()
            .replacingOccurrences(of: "-", with: " ")
            .replacingOccurrences(of: "_", with: " ")
            .split(whereSeparator: \.isWhitespace)
            .joined(separator: " ")
    }
}

// MARK: - GrowGoal / GrowSpace keys used by Sprout DB

extension GrowGoal {
    /// Sprout `purpose` field → app goal.
    var purposeKey: String {
        switch self {
        case .air: return "cleanerAir"
        case .edible: return "foodFromMyGarden"
        case .decor: return "beautifulGreenery"
        case .flower: return "flowersAndColour"
        case .healing: return "healingHerbs"
        case .easy: return "easyToLookAfter"
        }
    }

    static func fromPurposeKey(_ key: String) -> GrowGoal? {
        allCases.first { $0.purposeKey == key }
    }
}

extension GrowSpace {
    static func fromPlacementKey(_ key: String?) -> Set<GrowSpace> {
        guard let key, key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false else {
            return []
        }
        switch key {
        case "balcony":
            return [.balcony]
        case "outdoorSpaces":
            return [.outdoor, .terrace]
        case "windowsill", "indoor", "tabletopOrShelf", "livingRoom", "indoorCorners",
             "hanging", "kitchen", "office", "bedroom", "studyRoom", "bathroom",
             "coolRoom", "smallContainers":
            return [.indoor]
        default:
            return [.indoor]
        }
    }
}
