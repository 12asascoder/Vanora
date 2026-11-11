import Foundation

extension DoctorViewModel {
    func resolveGardenLink(store: AppStore) {
        gardenPlants = store.plants
        if let match = CareGardenPlantMatcher.match(name: detectedName, in: store.plants) {
            selectedPlantID = match.id
            gardenLink = .linked(match)
            return
        }
        if let selectedPlantID, let plant = store.plants.first(where: { $0.id == selectedPlantID }) {
            gardenLink = .linked(plant)
            return
        }
        if store.plants.count == 1, let only = store.plants.first {
            selectedPlantID = only.id
            gardenLink = .linked(only)
            return
        }
        selectedPlantID = nil
        if declinedGardenAdd || gardenPromptHandled || store.plants.isEmpty == false {
            gardenLink = .skipped
            return
        }
        gardenLink = .suggestAdd(CareGardenPlantMatcher.displayName(from: detectedName))
    }

    func addDetectedToGarden(store: AppStore) {
        let plant = store.addDetectedPlant(named: detectedName)
        gardenPlants = store.plants
        selectedPlantID = plant.id
        gardenLink = .linked(plant)
        declinedGardenAdd = false
        gardenPromptHandled = true
    }

    func skipGardenAdd() {
        declinedGardenAdd = true
        gardenPromptHandled = true
        selectedPlantID = nil
        gardenLink = .skipped
    }

    func markGardenPromptHandled() {
        gardenPromptHandled = true
    }

    func selectCareGardenPlant(_ id: UUID?) {
        selectedPlantID = id
        if let id, let plant = gardenPlants.first(where: { $0.id == id }) {
            gardenLink = .linked(plant)
            declinedGardenAdd = false
            gardenPromptHandled = true
            return
        }
        declinedGardenAdd = true
        gardenPromptHandled = true
        gardenLink = .skipped
    }

    func refreshLinkedName(from diagnosis: Diagnosis, store: AppStore) {
        guard let selectedPlantID, diagnosis.isUnsure == false else {
            return
        }
        store.renamePlant(id: selectedPlantID, to: diagnosis.plantName)
        gardenPlants = store.plants
        if let plant = gardenPlants.first(where: { $0.id == selectedPlantID }) {
            gardenLink = .linked(plant)
        }
    }
}
