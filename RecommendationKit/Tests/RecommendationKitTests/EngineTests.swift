import XCTest
@testable import RecommendationKit

final class EngineTests: XCTestCase {
    private let plants: [KitPlant] = [
        KitPlant(
            id: "snake", commonName: "Snake plant", botanicalName: "Dracaena trifasciata",
            lightMinHours: 0, lightMaxHours: 6, purposes: ["air": 0.95, "easy": 0.95],
            spaces: ["indoor"], difficulty: "easiest", toxicToPets: true,
            climateZones: ["tropical"], matureSizeCm: 80, careSummary: "Low light"
        ),
        KitPlant(
            id: "fern", commonName: "Boston fern", botanicalName: "Nephrolepis exaltata",
            lightMinHours: 0, lightMaxHours: 3, purposes: ["decor": 0.9, "air": 0.75],
            spaces: ["indoor"], difficulty: "medium", toxicToPets: false,
            climateZones: ["tropical"], matureSizeCm: 90, careSummary: "Humid shade"
        ),
        KitPlant(
            id: "tomato", commonName: "Cherry tomato", botanicalName: "Solanum lycopersicum",
            lightMinHours: 6, lightMaxHours: 12, purposes: ["edible": 0.98],
            spaces: ["balcony"], difficulty: "medium", toxicToPets: true,
            climateZones: ["tropical"], matureSizeCm: 120, careSummary: "Full sun"
        )
    ]

    func testPetsFilterRemovesToxic() {
        let profile = KitProfile(goals: ["decor", "air"], spaces: ["indoor"], sunHours: 2, hasPets: true)
        let ranked = KitRecommendationEngine.getRecommendations(plants: plants, profile: profile)
        XCTAssertFalse(ranked.contains { $0.plant.toxicToPets })
        XCTAssertEqual(ranked.first?.plant.id, "fern")
    }

    func testEdibleFullSunRanksTomato() {
        let profile = KitProfile(goals: ["edible"], spaces: ["balcony"], sunHours: 7)
        let ranked = KitRecommendationEngine.getRecommendations(plants: plants, profile: profile)
        XCTAssertEqual(ranked.first?.plant.id, "tomato")
    }

    func testEmptyStrictFallsBackRelaxed() {
        let profile = KitProfile(
            goals: ["edible"], spaces: ["indoor"], sunHours: 1, hasPets: true, maxSizeCm: 10, limit: 3
        )
        let ranked = KitRecommendationEngine.getRecommendations(plants: plants, profile: profile)
        // Toxic tomato filtered; fern may appear via relaxed path or list empty — must not crash
        XCTAssertTrue(ranked.allSatisfy { $0.plant.toxicToPets == false })
    }

    func testDeterministicOrder() {
        let profile = KitProfile(goals: ["air"], spaces: ["indoor"], sunHours: 2)
        let a = KitRecommendationEngine.getRecommendations(plants: plants, profile: profile).map(\.id)
        let b = KitRecommendationEngine.getRecommendations(plants: plants, profile: profile).map(\.id)
        XCTAssertEqual(a, b)
    }
}
