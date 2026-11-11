import Foundation

protocol PlantsServing: AnyObject {
    func loadGarden() -> [CareGardenPlant]
    func catalog() -> [CareCatalogPlant]
    func recommended(purposes: [PlantPurpose], spaces: [CareGrowSpace]) -> [CareCatalogPlant]
}

final class MockPlantsService: PlantsServing {
    func loadGarden() -> [CareGardenPlant] {
        MockPlantData.starterGarden()
    }

    func catalog() -> [CareCatalogPlant] {
        MockPlantData.catalog()
    }

    func recommended(purposes: [PlantPurpose], spaces: [CareGrowSpace]) -> [CareCatalogPlant] {
        catalog().filter { plant in
            let purposeMatch = purposes.isEmpty || plant.purposes.contains { purposes.contains($0) }
            let spaceMatch = spaces.isEmpty || plant.spaces.contains { spaces.contains($0) }
            return purposeMatch && spaceMatch
        }
        .sorted { lhs, rhs in
            if lhs.suitability == rhs.suitability {
                return lhs.name < rhs.name
            }
            return lhs.suitability > rhs.suitability
        }
    }
}
