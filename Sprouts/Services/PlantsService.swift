import Foundation

protocol PlantsServing: AnyObject {
    func loadGarden() -> [GardenPlant]
    func catalog() -> [CatalogPlant]
    func recommended(purposes: [PlantPurpose], spaces: [GrowSpace]) -> [CatalogPlant]
}

final class MockPlantsService: PlantsServing {
    func loadGarden() -> [GardenPlant] {
        MockPlantData.starterGarden()
    }

    func catalog() -> [CatalogPlant] {
        MockPlantData.catalog()
    }

    func recommended(purposes: [PlantPurpose], spaces: [GrowSpace]) -> [CatalogPlant] {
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
