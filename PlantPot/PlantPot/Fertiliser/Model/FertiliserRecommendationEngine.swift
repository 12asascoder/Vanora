import Foundation

// MARK: - Result

/// One recipe suggested for the garden, listed once with every plant it suits.
struct FertiliserRecommendation: Identifiable, Hashable, Sendable {
    let recipeID: FertiliserRecipe.ID
    /// Plants the recipe is suitable for, in garden order.
    let suitablePlants: [String]
    /// Plants it suits only under conditions such as a soil test or pH, in garden order.
    let conditionalPlants: [String]
    /// The best-supported reason among the matching plants.
    let reason: String
    /// The most relevant precaution, prefixed with the plant's name when the card lists several plants.
    let precaution: String
    let validationStatus: String

    var id: FertiliserRecipe.ID { recipeID }

    var classification: FertiliserSuitability {
        suitablePlants.isEmpty ? .conditional : .suitable
    }

    var plantCount: Int { suitablePlants.count + conditionalPlants.count }
}

/// A recipe that should not be used on some of the garden's plants.
struct FertiliserAvoidNote: Identifiable, Hashable, Sendable {
    let recipeID: FertiliserRecipe.ID
    let plants: [String]
    let reason: String

    var id: String { "\(recipeID)|\(reason)" }
}

/// Everything the Recommended section shows for the current garden.
struct FertiliserRecommendationResult: Hashable, Sendable {
    var recommendations: [FertiliserRecommendation] = []
    var avoidNotes: [FertiliserAvoidNote] = []
    /// Researched plants for which no recipe is sufficiently supported.
    var plantsWithoutMatch: [String] = []
    /// Plants whose species has not been researched yet.
    var plantsNotResearched: [String] = []
    /// Plants resting in the plant clinic, which get no feeding suggestions until they recover.
    var plantsResting: [String] = []
    var isGardenEmpty = false
    /// True when the bundled research data could not be read.
    var isDataMissing = false
}

// MARK: - Engine

/// Matches the plants in My Garden to recipes using each species' researched needs.
enum FertiliserRecommendationEngine {
    static func recommend(
        for plants: [GardenPlant],
        data: FertiliserRecommendationData,
        recipes: [FertiliserRecipe]
    ) -> FertiliserRecommendationResult {
        var result = FertiliserRecommendationResult()
        guard !plants.isEmpty else {
            result.isGardenEmpty = true
            return result
        }
        guard !data.isEmpty else {
            result.isDataMissing = true
            return result
        }
        let available = Set(recipes.map(\.id))
        var collector = Collector()
        for plant in plants {
            guard let profile = data.profile(for: plant) else {
                result.plantsNotResearched.append(plant.name)
                continue
            }
            if plant.isInClinic {
                result.plantsResting.append(plant.name)
                continue
            }
            let matches = (data.matchesByPlant[profile.id] ?? []).filter {
                $0.showInRecommended && available.contains($0.fertiliserID)
            }
            var hasSuggestion = false
            for match in matches {
                switch match.classification {
                case .suitable, .conditional:
                    collector.add(match, plantName: plant.name)
                    hasSuggestion = true
                case .avoid:
                    collector.addAvoid(match, plantName: plant.name)
                case .insufficientEvidence:
                    break
                }
            }
            if !hasSuggestion {
                result.plantsWithoutMatch.append(plant.name)
            }
        }
        result.recommendations = collector.recommendations()
        result.avoidNotes = collector.avoidNotes()
        result.plantsWithoutMatch = result.plantsWithoutMatch.uniquedInOrder()
        result.plantsNotResearched = result.plantsNotResearched.uniquedInOrder()
        result.plantsResting = result.plantsResting.uniquedInOrder()
        return result
    }

    /// Gathers matches per recipe so that each recipe appears only once.
    private struct Collector {
        private var entries: [FertiliserRecipe.ID: [CollectedEntry]] = [:]
        private var order: [FertiliserRecipe.ID] = []
        private var avoids: [String: CollectedAvoid] = [:]
        private var avoidOrder: [String] = []

        mutating func add(_ match: FertiliserMatch, plantName: String) {
            if entries[match.fertiliserID] == nil {
                order.append(match.fertiliserID)
            }
            entries[match.fertiliserID, default: []].append(CollectedEntry(plantName: plantName, match: match))
        }

        mutating func addAvoid(_ match: FertiliserMatch, plantName: String) {
            let key = "\(match.fertiliserID)|\(match.cardReason)"
            if avoids[key] == nil {
                avoidOrder.append(key)
                avoids[key] = CollectedAvoid(recipeID: match.fertiliserID, reason: match.cardReason)
            }
            avoids[key]?.plants.append(plantName)
        }

        func recommendations() -> [FertiliserRecommendation] {
            let built = order.compactMap { recipeID -> FertiliserRecommendation? in
                guard let list = entries[recipeID], !list.isEmpty else {
                    return nil
                }
                // Suitable entries first, then conditional ones, each in garden order.
                let ranked = list.filter { $0.match.classification == .suitable }
                    + list.filter { $0.match.classification != .suitable }
                let suitable = list.filter { $0.match.classification == .suitable }.map(\.plantName).uniquedInOrder()
                let conditional = list.filter { $0.match.classification == .conditional }
                    .map(\.plantName).uniquedInOrder().filter { !suitable.contains($0) }
                let isSinglePlant = suitable.count + conditional.count == 1
                let precaution = ranked.first { !$0.match.cardPrecaution.isEmpty }.map { entry in
                    isSinglePlant ? entry.match.cardPrecaution : "\(entry.plantName): \(entry.match.cardPrecaution)"
                } ?? ""
                return FertiliserRecommendation(
                    recipeID: recipeID,
                    suitablePlants: suitable,
                    conditionalPlants: conditional,
                    reason: ranked[0].match.cardReason,
                    precaution: precaution,
                    validationStatus: ranked[0].match.validationStatus
                )
            }
            return built.sorted { lhs, rhs in
                if lhs.suitablePlants.count != rhs.suitablePlants.count {
                    return lhs.suitablePlants.count > rhs.suitablePlants.count
                }
                if lhs.plantCount != rhs.plantCount {
                    return lhs.plantCount > rhs.plantCount
                }
                return lhs.recipeID < rhs.recipeID
            }
        }

        func avoidNotes() -> [FertiliserAvoidNote] {
            avoidOrder.compactMap { key in
                avoids[key].map {
                    FertiliserAvoidNote(recipeID: $0.recipeID, plants: $0.plants.uniquedInOrder(), reason: $0.reason)
                }
            }
        }
    }
}

/// One plant's match, kept while matches are grouped by recipe.
private struct CollectedEntry {
    let plantName: String
    let match: FertiliserMatch
}

/// Plants that share one avoid reason for one recipe.
private struct CollectedAvoid {
    let recipeID: FertiliserRecipe.ID
    let reason: String
    var plants: [String] = []
}

extension Sequence where Element: Hashable {
    /// The elements in their original order, without repeats.
    func uniquedInOrder() -> [Element] {
        var seen = Set<Element>()
        return filter { seen.insert($0).inserted }
    }
}
