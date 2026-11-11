import Foundation
import UIKit

extension AppStore {
    func addPlant(_ plant: CareCatalogPlant, room: String, photo: UIImage? = nil) {
        var garden = gardenPlant(from: plant, room: room, status: .healthy)
        garden.isSelected = true
        garden.lastWateredKnown = false
        garden.photoData = photo.flatMap { $0.jpegData(compressionQuality: 0.72) }
        plants.removeAll { $0.name == plant.name }
        plants.insert(garden, at: 0)
        Haptics.success()
    }

    func addDetectedPlant(named rawName: String) -> CareGardenPlant {
        let name = CareGardenPlantMatcher.gardenName(from: rawName)
        if let existing = plants.first(where: {
            $0.name.compare(name, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
        }) {
            return existing
        }
        if let catalogPlant = CareGardenPlantMatcher.catalogMatch(name: name, in: catalog)
            ?? CareGardenPlantMatcher.catalogMatch(name: rawName, in: catalog) {
            addPlant(catalogPlant, room: catalogPlant.suggestedRoom)
            if let index = plants.firstIndex(where: { $0.name == catalogPlant.name }) {
                plants[index].status = .attention
                return plants[index]
            }
        }
        let plant = CareGardenPlant(
            id: UUID(),
            name: name,
            scientificName: "",
            imageName: "",
            room: "Living room",
            status: .attention,
            tags: ["Diagnosed"],
            suitability: 70,
            care: MockPlantData.defaultCare,
            isSelected: true,
            isWishlisted: false,
            lastWatered: Date(),
            lastWateredKnown: false,
            needsMist: false,
            photoData: nil
        )
        plants.insert(plant, at: 0)
        Haptics.success()
        return plant
    }

    func renamePlant(id: UUID, to name: String) {
        guard let index = plants.firstIndex(where: { $0.id == id }) else { return }
        plants[index].name = CareGardenPlantMatcher.gardenName(from: name)
    }

    func markRecovered(plantName: String) {
        let needle = plantName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard needle.isEmpty == false else { return }
        for index in plants.indices where plants[index].name.localizedCaseInsensitiveContains(needle) {
            plants[index].status = .healthy
        }
    }

    private func gardenPlant(
        from item: CareCatalogPlant,
        room: String,
        status: PlantHealthStatus
    ) -> CareGardenPlant {
        CareGardenPlant(
            id: UUID(),
            name: item.name,
            scientificName: item.scientificName,
            imageName: item.imageName,
            room: room,
            status: status,
            tags: item.tags,
            suitability: item.suitability,
            care: MockPlantData.defaultCare,
            isSelected: false,
            isWishlisted: false,
            lastWatered: Date(),
            lastWateredKnown: true,
            needsMist: false,
            photoData: nil
        )
    }
}
