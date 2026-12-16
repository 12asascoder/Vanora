import Foundation

// MARK: - Models

struct PlantRecord: Identifiable, Hashable, Codable, Sendable {
    let id: String
    let commonName: String
    let botanicalName: String
    let imageRef: String
    let lightMinHours: Double
    let lightMaxHours: Double
    let waterNeeds: String
    let humidity: String
    let tempMinC: Double
    let tempMaxC: Double
    let indoorOk: Bool
    let outdoorOk: Bool
    let matureSizeCm: Double
    let growthRate: String
    let purposes: [String: Double]
    let spaces: [String]
    let difficulty: String
    let toxicToPets: Bool
    let climateZones: [String]
    let careSummary: String
}

struct RecommendationWeights: Hashable, Codable, Sendable {
    var purpose: Double
    var light: Double
    var space: Double
    var climate: Double
    var difficulty: Double

    static let `default` = RecommendationWeights(
        purpose: 0.3, light: 0.2, space: 0.15, climate: 0.25, difficulty: 0.1
    )
}

struct RecommendationProfile: Hashable, Sendable {
    var goals: Set<GrowGoal>
    var spaces: Set<GrowSpace>
    var sun: SunAmount
    /// This week's forecast low and high for the user's city (Open-Meteo). Nil before the weather loads.
    var weekLowC: Double?
    var weekHighC: Double?
    var hasPets: Bool
    var prefersEasy: Bool
    var maxSizeCm: Double?
    var limit: Int

    init(
        goals: Set<GrowGoal>,
        spaces: Set<GrowSpace>,
        sun: SunAmount,
        weekLowC: Double? = nil,
        weekHighC: Double? = nil,
        hasPets: Bool = false,
        prefersEasy: Bool = false,
        maxSizeCm: Double? = nil,
        limit: Int = 5
    ) {
        self.goals = goals
        self.spaces = spaces
        self.sun = sun
        self.weekLowC = weekLowC
        self.weekHighC = weekHighC
        self.hasPets = hasPets
        self.prefersEasy = prefersEasy || goals.contains(.easy)
        self.maxSizeCm = maxSizeCm
        self.limit = max(limit, 1)
    }

    var sunHours: Double {
        switch sun {
        case .little: return 2
        case .partial: return 4.5
        case .lots: return 7
        case .none: return 0
        }
    }
}

struct RankedPlant: Identifiable, Hashable, Sendable {
    let plant: PlantRecord
    let score: Double
    let reason: String
    let relaxed: Bool
    var confidence: Double = 0.55
    var warnings: [String] = []
    var sources: [String] = ["plantpot-seed"]

    var id: String { plant.id }
}

struct RecommendationSeedFile: Codable, Sendable {
    var weights: RecommendationWeights
    var plants: [PlantRecord]
}

// MARK: - Engine

enum RecommendationEngine {
    private static let bundledSeed: RecommendationSeedFile = {
        if let url = Bundle.main.url(forResource: "recommendation_seed", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode(RecommendationSeedFile.self, from: data) {
            return decoded
        }
        return RecommendationSeedFile(weights: .default, plants: [])
    }()

    /// Purpose DB first, then seed care data overlaid for matching names.
    private static let mergedCatalog: [PlantRecord] = merge(
        purpose: PurposePlantLibrary.plantRecords,
        seed: bundledSeed.plants
    )

    static var weights: RecommendationWeights { bundledSeed.weights }
    static var catalog: [PlantRecord] { mergedCatalog }

    /// Merges Sprout purpose plants with the larger care seed.
    private static func merge(purpose: [PlantRecord], seed: [PlantRecord]) -> [PlantRecord] {
        var byName: [String: PlantRecord] = [:]
        var order: [String] = []

        for plant in purpose {
            let key = PurposePlantLibrary.normalized(plant.commonName)
            byName[key] = plant
            order.append(key)
        }

        for plant in seed {
            let key = PurposePlantLibrary.normalized(plant.commonName)
            if let purposePlant = byName[key] {
                byName[key] = overlay(seed: plant, purpose: purposePlant)
            } else {
                byName[key] = plant
                order.append(key)
            }
        }
        return order.compactMap { byName[$0] }
    }

    /// Keep Sprout purposes/spaces; prefer seed care fields when present.
    private static func overlay(seed: PlantRecord, purpose: PlantRecord) -> PlantRecord {
        PlantRecord(
            id: purpose.id.isEmpty ? seed.id : purpose.id,
            commonName: purpose.commonName.isEmpty ? seed.commonName : purpose.commonName,
            botanicalName: seed.botanicalName.isEmpty ? purpose.botanicalName : seed.botanicalName,
            imageRef: seed.imageRef.isEmpty ? purpose.imageRef : seed.imageRef,
            lightMinHours: seed.lightMinHours,
            lightMaxHours: seed.lightMaxHours,
            waterNeeds: seed.waterNeeds.isEmpty ? purpose.waterNeeds : seed.waterNeeds,
            humidity: seed.humidity.isEmpty ? purpose.humidity : seed.humidity,
            tempMinC: seed.tempMinC,
            tempMaxC: seed.tempMaxC,
            indoorOk: purpose.indoorOk || seed.indoorOk,
            outdoorOk: purpose.outdoorOk || seed.outdoorOk,
            matureSizeCm: seed.matureSizeCm > 0 ? seed.matureSizeCm : purpose.matureSizeCm,
            growthRate: seed.growthRate.isEmpty ? purpose.growthRate : seed.growthRate,
            purposes: purpose.purposes.isEmpty ? seed.purposes : purpose.purposes,
            spaces: purpose.spaces.isEmpty ? seed.spaces : Array(Set(purpose.spaces + seed.spaces)).sorted(),
            difficulty: seed.difficulty.isEmpty ? purpose.difficulty : seed.difficulty,
            toxicToPets: seed.toxicToPets,
            climateZones: seed.climateZones.isEmpty ? purpose.climateZones : seed.climateZones,
            careSummary: seed.careSummary.isEmpty ? purpose.careSummary : seed.careSummary
        )
    }

    static func getRecommendations(
        profile: RecommendationProfile,
        plants: [PlantRecord]? = nil,
        weights: RecommendationWeights? = nil
    ) -> [RankedPlant] {
        let source = plants ?? catalog
        let weights = weights ?? Self.weights
        guard source.isEmpty == false else {
            return []
        }

        let strictPool = filter(source, profile: profile, strict: true)
        let strict = rank(strictPool, profile: profile, weights: weights, relaxed: false)
        if strict.isEmpty == false {
            return Array(diversify(strict).prefix(profile.limit))
        }

        let relaxedPool = filter(source, profile: profile, strict: false)
        let relaxed = rank(relaxedPool, profile: profile, weights: weights, relaxed: true)
        return Array(diversify(relaxed).prefix(profile.limit))
    }

    // MARK: Filters

    static func filter(_ plants: [PlantRecord], profile: RecommendationProfile, strict: Bool) -> [PlantRecord] {
        plants.filter { plant in
            if profile.hasPets, plant.toxicToPets {
                return false
            }
            if let maxSize = profile.maxSizeCm, plant.matureSizeCm > maxSize {
                return false
            }
            if strict {
                if profile.sunHours < plant.lightMinHours - 0.5 {
                    return false
                }
                if profile.sunHours > plant.lightMaxHours + 2 {
                    return false
                }
                if spaceMatch(plant: plant, spaces: profile.spaces) == false {
                    return false
                }
                if indoorOutdoorMatch(plant: plant, spaces: profile.spaces) == false {
                    return false
                }
            }
            return true
        }
    }

    // MARK: Scoring

    static func rank(
        _ plants: [PlantRecord],
        profile: RecommendationProfile,
        weights: RecommendationWeights,
        relaxed: Bool
    ) -> [RankedPlant] {
        plants.map { plant in
            let purpose = purposeScore(plant: plant, goals: profile.goals)
            let light = lightScore(plant: plant, hours: profile.sunHours)
            let space = spaceScore(plant: plant, spaces: profile.spaces)
            let climate = temperatureScore(plant: plant, profile: profile)
            let difficulty = difficultyScore(plant: plant, prefersEasy: profile.prefersEasy)
            let total =
                purpose * weights.purpose
                + light * weights.light
                + space * weights.space
                + climate * weights.climate
                + difficulty * weights.difficulty
            var warnings: [String] = []
            if plant.toxicToPets {
                warnings.append("Toxic to pets if ingested.")
            }
            if (plant.purposes["air"] ?? 0) > 0.4 {
                warnings.append("Air-quality benefit is modest; not a substitute for ventilation.")
            }
            var confidence = min(0.55, 0.35 + total * 0.35)
            if relaxed {
                confidence *= 0.85
                warnings.append("Relaxed match — confirm light and space fit.")
            }
            let purposeReason = PurposePlantLibrary.reason(forPlantID: plant.id, goals: profile.goals)
            let purposeSources = PurposePlantLibrary.sources(forPlantID: plant.id, goals: profile.goals)
            return RankedPlant(
                plant: plant,
                score: (total * 100).rounded() / 100,
                reason: purposeReason ?? reason(for: plant, profile: profile, purpose: purpose, light: light),
                relaxed: relaxed,
                confidence: (confidence * 1000).rounded() / 1000,
                warnings: warnings,
                sources: purposeSources.isEmpty ? ["plantpot-seed"] : purposeSources
            )
        }
        .sorted {
            if $0.score == $1.score {
                return $0.plant.commonName < $1.plant.commonName
            }
            return $0.score > $1.score
        }
    }

    static func diversify(_ ranked: [RankedPlant]) -> [RankedPlant] {
        var seenFamilies: Set<String> = []
        var unique: [RankedPlant] = []
        var rest: [RankedPlant] = []
        for item in ranked {
            let family = item.plant.botanicalName.split(separator: " ").first.map(String.init) ?? item.plant.id
            if seenFamilies.insert(family).inserted {
                unique.append(item)
            } else {
                rest.append(item)
            }
        }
        return unique + rest
    }
}
