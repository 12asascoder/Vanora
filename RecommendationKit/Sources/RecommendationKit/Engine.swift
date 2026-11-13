import Foundation

public struct KitPlant: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    public let commonName: String
    public let botanicalName: String
    public let lightMinHours: Double
    public let lightMaxHours: Double
    public let purposes: [String: Double]
    public let spaces: [String]
    public let difficulty: String
    public let toxicToPets: Bool
    public let climateZones: [String]
    public let matureSizeCm: Double
    public let careSummary: String

    public init(
        id: String,
        commonName: String,
        botanicalName: String,
        lightMinHours: Double,
        lightMaxHours: Double,
        purposes: [String: Double],
        spaces: [String],
        difficulty: String,
        toxicToPets: Bool,
        climateZones: [String],
        matureSizeCm: Double,
        careSummary: String
    ) {
        self.id = id
        self.commonName = commonName
        self.botanicalName = botanicalName
        self.lightMinHours = lightMinHours
        self.lightMaxHours = lightMaxHours
        self.purposes = purposes
        self.spaces = spaces
        self.difficulty = difficulty
        self.toxicToPets = toxicToPets
        self.climateZones = climateZones
        self.matureSizeCm = matureSizeCm
        self.careSummary = careSummary
    }
}

public struct KitWeights: Hashable, Codable, Sendable {
    public var purpose: Double
    public var light: Double
    public var space: Double
    public var climate: Double
    public var difficulty: Double

    public static let `default` = KitWeights(
        purpose: 0.35, light: 0.25, space: 0.2, climate: 0.1, difficulty: 0.1
    )

    public init(purpose: Double, light: Double, space: Double, climate: Double, difficulty: Double) {
        self.purpose = purpose
        self.light = light
        self.space = space
        self.climate = climate
        self.difficulty = difficulty
    }
}

public struct KitProfile: Hashable, Sendable {
    public var goals: Set<String>
    public var spaces: Set<String>
    public var sunHours: Double
    public var climateZone: String
    public var hasPets: Bool
    public var prefersEasy: Bool
    public var maxSizeCm: Double?
    public var limit: Int

    public init(
        goals: Set<String>,
        spaces: Set<String>,
        sunHours: Double,
        climateZone: String = "tropical",
        hasPets: Bool = false,
        prefersEasy: Bool = false,
        maxSizeCm: Double? = nil,
        limit: Int = 5
    ) {
        self.goals = goals
        self.spaces = spaces
        self.sunHours = sunHours
        self.climateZone = climateZone
        self.hasPets = hasPets
        self.prefersEasy = prefersEasy
        self.maxSizeCm = maxSizeCm
        self.limit = max(limit, 1)
    }
}

public struct KitRanked: Identifiable, Hashable, Sendable {
    public let plant: KitPlant
    public let score: Double
    public let reason: String
    public let relaxed: Bool
    public var id: String { plant.id }
}

public enum KitRecommendationEngine {
    public static func getRecommendations(
        plants: [KitPlant],
        profile: KitProfile,
        weights: KitWeights = .default
    ) -> [KitRanked] {
        let strict = rank(filter(plants, profile: profile, strict: true), profile: profile, weights: weights, relaxed: false)
        if strict.isEmpty == false {
            return Array(diversify(strict).prefix(profile.limit))
        }
        let relaxed = rank(filter(plants, profile: profile, strict: false), profile: profile, weights: weights, relaxed: true)
        return Array(diversify(relaxed).prefix(profile.limit))
    }

    public static func filter(_ plants: [KitPlant], profile: KitProfile, strict: Bool) -> [KitPlant] {
        plants.filter { plant in
            if profile.hasPets, plant.toxicToPets { return false }
            if let maxSize = profile.maxSizeCm, plant.matureSizeCm > maxSize { return false }
            if strict {
                if profile.sunHours < plant.lightMinHours - 0.5 { return false }
                if profile.sunHours > plant.lightMaxHours + 2 { return false }
                if profile.spaces.isEmpty == false,
                   profile.spaces.isDisjoint(with: Set(plant.spaces)) {
                    return false
                }
            }
            return true
        }
    }

    public static func rank(
        _ plants: [KitPlant],
        profile: KitProfile,
        weights: KitWeights,
        relaxed: Bool
    ) -> [KitRanked] {
        plants.map { plant in
            let purpose = purposeScore(plant: plant, goals: profile.goals)
            let light = lightScore(plant: plant, hours: profile.sunHours)
            let space: Double = {
                if profile.spaces.isEmpty { return 0.5 }
                return profile.spaces.isDisjoint(with: Set(plant.spaces)) ? 0.2 : 1
            }()
            let climate = plant.climateZones.contains(profile.climateZone) ? 1.0 : 0.35
            let easy = plant.difficulty == "easy" || plant.difficulty == "easiest"
            let difficulty = profile.prefersEasy ? (easy ? 1.0 : 0.35) : 0.7
            let total =
                purpose * weights.purpose
                + light * weights.light
                + space * weights.space
                + climate * weights.climate
                + difficulty * weights.difficulty
            return KitRanked(
                plant: plant,
                score: (total * 100).rounded() / 100,
                reason: plant.careSummary,
                relaxed: relaxed
            )
        }
        .sorted {
            if $0.score == $1.score { return $0.plant.commonName < $1.plant.commonName }
            return $0.score > $1.score
        }
    }

    public static func diversify(_ ranked: [KitRanked]) -> [KitRanked] {
        var seen: Set<String> = []
        var unique: [KitRanked] = []
        var rest: [KitRanked] = []
        for item in ranked {
            let family = item.plant.botanicalName.split(separator: " ").first.map(String.init) ?? item.plant.id
            if seen.insert(family).inserted {
                unique.append(item)
            } else {
                rest.append(item)
            }
        }
        return unique + rest
    }

    private static func purposeScore(plant: KitPlant, goals: Set<String>) -> Double {
        guard goals.isEmpty == false else { return 0.5 }
        let scores = goals.compactMap { plant.purposes[$0] }
        guard scores.isEmpty == false else { return 0.15 }
        return scores.reduce(0, +) / Double(scores.count)
    }

    private static func lightScore(plant: KitPlant, hours: Double) -> Double {
        if hours < plant.lightMinHours {
            return max(0, 1 - (plant.lightMinHours - hours) / 4)
        }
        if hours > plant.lightMaxHours {
            return max(0, 1 - (hours - plant.lightMaxHours) / 4)
        }
        return 1
    }
}
