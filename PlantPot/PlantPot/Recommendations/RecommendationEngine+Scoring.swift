import Foundation

// MARK: - Score helpers

extension RecommendationEngine {
    static func purposeScore(plant: PlantRecord, goals: Set<GrowGoal>) -> Double {
        guard goals.isEmpty == false else {
            return 0.5
        }
        // A goal the plant doesn't serve counts as 0, so a plant serving all your goals beats one serving one.
        let scores = goals.map { plant.purposes[$0.rawValue] ?? 0 }
        return max(0.15, scores.reduce(0, +) / Double(scores.count))
    }

    /// Uses the plant's real light need from `HomePlant` when it is seeded, else the seed file's range.
    static func lightScore(plant: PlantRecord, hours: Double) -> Double {
        let (low, high) = HomePlant.named(plant.commonName).map(sunHours(for:))
            ?? (plant.lightMinHours, plant.lightMaxHours)
        if hours < low {
            return max(0, 1 - (low - hours) / 4)
        }
        if hours > high {
            return max(0, 1 - (hours - high) / 4)
        }
        return 1
    }

    /// Direct-sun hours a plant is happy with, by its light need.
    static func sunHours(for plant: HomePlant) -> (Double, Double) {
        switch plant.light {
        case .fullSun: return (6, 12)
        case .bright: return (3, 6)
        case .partShade: return (2, 5)
        case .medium: return (1, 4)
        case .low: return (0, 2)
        }
    }

    /// How well this week's temperatures sit inside the plant's range. Balconies, terraces and
    /// gardens feel the real forecast; indoor-only gardens stay around 18–28 °C.
    static func temperatureScore(plant: PlantRecord, profile: RecommendationProfile) -> Double {
        let outdoors = profile.spaces.contains { $0 != .indoor }
        let low: Double
        let high: Double
        if outdoors {
            guard let weekLow = profile.weekLowC, let weekHigh = profile.weekHighC else {
                return 0.6  // weather not loaded yet: don't claim a perfect fit
            }
            low = weekLow
            high = weekHigh
        } else {
            low = 18
            high = 28
        }
        let tooCold = max(0, plant.tempMinC - low)
        let tooHot = max(0, high - plant.tempMaxC)
        return max(0, 1 - (tooCold + tooHot) / 8)
    }

    static func spaceScore(plant: PlantRecord, spaces: Set<GrowSpace>) -> Double {
        if spaces.isEmpty {
            return 0.5
        }
        return spaceMatch(plant: plant, spaces: spaces) ? 1 : 0.2
    }

    static func difficultyScore(plant: PlantRecord, prefersEasy: Bool) -> Double {
        let easy = plant.difficulty == "easiest" || plant.difficulty == "easy"
        if prefersEasy {
            return easy ? 1 : 0.35
        }
        switch plant.difficulty {
        case "easiest", "easy": return 1
        case "hard", "expert": return 0.4
        default: return 0.7
        }
    }

    static func spaceMatch(plant: PlantRecord, spaces: Set<GrowSpace>) -> Bool {
        let wanted = Set(spaces.map(\.rawValue))
        return wanted.isEmpty || wanted.isDisjoint(with: Set(plant.spaces)) == false
    }

    static func indoorOutdoorMatch(plant: PlantRecord, spaces: Set<GrowSpace>) -> Bool {
        if spaces.contains(.indoor), plant.indoorOk == false {
            return false
        }
        let outdoors: Set<GrowSpace> = [.outdoor, .balcony, .terrace]
        if spaces.isDisjoint(with: outdoors) == false, plant.outdoorOk == false, spaces.contains(.indoor) == false {
            // Balcony-only indoor plants are allowed on balcony via spaces list.
            return plant.spaces.contains(where: { spaces.map(\.rawValue).contains($0) })
        }
        return true
    }

    static func reason(
        for plant: PlantRecord,
        profile: RecommendationProfile,
        purpose: Double,
        light: Double
    ) -> String {
        var parts: [String] = []
        if light >= 0.85 {
            let lowSun = profile.sun == .little || profile.sun == .none
            parts.append(lowSun ? "Thrives in low light" : "Matches your sun hours")
        }
        let bestGoal = profile.goals.max { left, right in
            (plant.purposes[left.rawValue] ?? 0) < (plant.purposes[right.rawValue] ?? 0)
        }
        if let goal = bestGoal, (plant.purposes[goal.rawValue] ?? 0) >= 0.7 {
            parts.append("great for \(goal.title.lowercased())")
        }
        if parts.isEmpty {
            return plant.careSummary
        }
        return parts.joined(separator: " and ") + "."
    }
}
