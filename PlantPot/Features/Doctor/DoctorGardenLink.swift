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

    func addDetectedToGarden(app: AppModel, store: AppStore) {
        guard let planted = app.addDiagnosedPlant(named: detectedName) else {
            return
        }
        store.plants = app.plants.map { plant in
            CareGardenPlant(
                id: GardenClinicSync.careUUID(for: plant.id),
                name: plant.name,
                scientificName: "",
                imageName: plant.artName,
                room: plant.spot,
                status: plant.health == .thriving ? .healthy : .attention,
                tags: [plant.health.title],
                suitability: 80,
                care: MockPlantData.defaultCare,
                isSelected: plant.id == planted.id,
                isWishlisted: false,
                lastWatered: plant.lastWatered,
                lastWateredKnown: true,
                needsMist: false,
                photoData: nil
            )
        }
        gardenPlants = store.plants
        let careID = GardenClinicSync.careUUID(for: planted.id)
        selectedPlantID = careID
        if let linked = store.plants.first(where: { $0.id == careID }) {
            gardenLink = .linked(linked)
        }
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

    func refreshLinkedName(from diagnosis: Diagnosis, app: AppModel, store: AppStore) {
        guard let selectedPlantID, diagnosis.isUnsure == false else {
            return
        }
        let name = CareGardenPlantMatcher.gardenName(from: diagnosis.plantName)
        if let gardenID = GardenClinicSync.gardenID(
            for: selectedPlantID,
            plantName: name,
            in: app
        ) {
            app.renamePlant(gardenID, to: name)
        }
        store.renamePlant(id: selectedPlantID, to: name)
        gardenPlants = store.plants
        if let plant = gardenPlants.first(where: { $0.id == selectedPlantID }) {
            gardenLink = .linked(plant)
        }
    }
}
