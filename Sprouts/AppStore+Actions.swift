import Foundation
import SwiftData
import UIKit

extension AppStore {
    func completeOnboarding(
        with selected: [CatalogPlant],
        room: String? = nil,
        wishlisted: Set<UUID> = []
    ) {
        let added = selected.map { item in
            var plant = gardenPlant(
                from: item,
                room: room ?? item.suggestedRoom,
                status: .healthy
            )
            plant.isWishlisted = wishlisted.contains(item.id)
            return plant
        }
        plants = added
        session.hasCompletedOnboarding = true
        profile.name = session.userName
        persistAll()
        Haptics.success()
    }

    func addPlant(_ plant: CatalogPlant, room: String, photo: UIImage? = nil) {
        var garden = gardenPlant(from: plant, room: room, status: .healthy)
        garden.isSelected = true
        garden.lastWateredKnown = false
        garden.photoData = photo.flatMap { $0.jpegData(compressionQuality: 0.72) }
        plants.removeAll { $0.name == plant.name }
        plants.insert(garden, at: 0)
        persistAll()
        Haptics.success()
    }

    func addDetectedPlant(named rawName: String) -> GardenPlant {
        let name = GardenPlantMatcher.gardenName(from: rawName)
        if let existing = plants.first(where: {
            $0.name.compare(name, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
        }) {
            return existing
        }
        if let catalogPlant = GardenPlantMatcher.catalogMatch(name: name, in: catalog)
            ?? GardenPlantMatcher.catalogMatch(name: rawName, in: catalog) {
            addPlant(catalogPlant, room: catalogPlant.suggestedRoom)
            if let index = plants.firstIndex(where: { $0.name == catalogPlant.name }) {
                plants[index].status = .attention
                persistAll()
                return plants[index]
            }
        }
        let plant = GardenPlant(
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
        persistAll()
        Haptics.success()
        return plant
    }

    func renamePlant(id: UUID, to name: String) {
        applyResolvedName(id: id, name: name, scientific: nil)
    }

    func resolveGenericPlantNames() async {
        let ids = plants.filter { GardenPlantMatcher.isGenericName($0.name) }.map(\.id)
        for id in ids {
            await resolveGenericPlant(id: id)
        }
    }

    private func resolveGenericPlant(id: UUID) async {
        guard let plant = plants.first(where: { $0.id == id }) else {
            return
        }
        if GardenPlantMatcher.isGenericName(plant.scientificName) == false {
            applyResolvedName(
                id: id,
                name: GardenPlantMatcher.displayName(from: plant.scientificName),
                scientific: plant.scientificName
            )
            return
        }
        guard let data = plant.photoData, let image = UIImage(data: data) else {
            applyResolvedName(id: id, name: GardenPlantMatcher.gardenName(from: plant.name), scientific: nil)
            return
        }
        let result = detector.detect(in: image)
        let resolved = GardenPlantMatcher.gardenName(from: result.label)
        if result.isPlant, GardenPlantMatcher.isGenericName(resolved) == false {
            applyResolvedName(id: id, name: resolved, scientific: result.label)
            return
        }
        applyResolvedName(id: id, name: GardenPlantMatcher.gardenName(from: plant.name), scientific: nil)
    }

    private func applyResolvedName(id: UUID, name: String, scientific: String?) {
        guard name.isEmpty == false,
              let index = plants.firstIndex(where: { $0.id == id }) else {
            return
        }
        guard GardenPlantMatcher.isGenericName(plants[index].name) else {
            return
        }
        let nextScientific: String?
        if let scientific, GardenPlantMatcher.isGenericName(scientific) == false {
            nextScientific = scientific
        } else {
            nextScientific = nil
        }
        let scientificUnchanged = nextScientific == nil
            || plants[index].scientificName == nextScientific
        if plants[index].name == name, scientificUnchanged {
            return
        }
        plants[index].name = name
        if let nextScientific {
            plants[index].scientificName = nextScientific
        }
        persistAll()
    }

    func toggleWishlist(_ plant: GardenPlant) {
        if let index = plants.firstIndex(where: { $0.id == plant.id }) {
            plants[index].isWishlisted.toggle()
        } else {
            var copy = plant
            copy.isWishlisted = true
            plants.append(copy)
        }
        persistAll()
        Haptics.tap()
    }

    func bumpFontScale(_ direction: Int) {
        let next = fontScale + Double(direction) * Double(SproutTheme.fontScaleStep)
        let clamped = min(Double(SproutTheme.fontScaleMax), max(Double(SproutTheme.fontScaleMin), next))
        fontScale = (clamped * 100).rounded() / 100
        SproutTheme.fontScale = CGFloat(fontScale)
        persistAll()
        Haptics.tap()
    }

    var fontScaleLabel: String {
        if fontScale <= 0.9 { return "Small" }
        if fontScale >= 1.25 { return "Extra large" }
        if fontScale >= 1.1 { return "Large" }
        return "Default"
    }

    func water(_ plant: GardenPlant) {
        guard let index = plants.firstIndex(where: { $0.id == plant.id }) else { return }
        plants[index].lastWatered = Date()
        plants[index].lastWateredKnown = true
        if plants[index].status == .attention {
            plants[index].status = .healthy
        }
        persistAll()
        Haptics.success()
    }

    func mist(_ plant: GardenPlant) {
        guard let index = plants.firstIndex(where: { $0.id == plant.id }) else { return }
        plants[index].needsMist = false
        persistAll()
        Haptics.tap()
    }

    func moveToBrighterSpot(_ plant: GardenPlant) {
        guard let index = plants.firstIndex(where: { $0.id == plant.id }) else { return }
        plants[index].room = "Living room"
        plants[index].tags.removeAll { $0.localizedCaseInsensitiveContains("low light") }
        plants[index].tags.append("Bright indirect")
        persistAll()
        Haptics.success()
    }

    func markRecovered(plantName: String) {
        if let index = plants.firstIndex(where: { $0.name == plantName }) {
            plants[index].status = .healthy
            persistAll()
        }
    }

    func startBatch(from recipe: CatalogFertilizerRecipe) {
        _ = resumeOrStartBatch(from: recipe)
    }

    func resumeOrStartBatch(from recipe: CatalogFertilizerRecipe) -> FertilizerBatch {
        if let existing = batches.first(where: {
            $0.recipeName == recipe.name && $0.isComplete == false
        }) {
            return existing
        }
        let batch = FertilizerBatch(
            id: UUID(),
            name: recipe.name,
            recipeName: recipe.name,
            stage: .collecting,
            progress: 0,
            startedOn: Date(),
            notes: "",
            isComplete: false,
            currentStep: 0
        )
        batches.insert(batch, at: 0)
        persistAll()
        Haptics.success()
        return batch
    }

    func saveBatchProgress(
        _ batch: FertilizerBatch,
        step: Int,
        notes: String,
        complete: Bool
    ) {
        guard let index = batches.firstIndex(where: { $0.id == batch.id }) else { return }
        let total = recipe(named: batch.recipeName)?.steps.count ?? max(step, 1)
        batches[index].currentStep = step
        batches[index].notes = notes
        batches[index].isComplete = complete
        batches[index].progress = complete ? 1 : Double(step) / Double(total)
        if complete {
            batches[index].stage = .ready
        }
        persistAll()
    }

    func recipe(named name: String) -> CatalogFertilizerRecipe? {
        if name == MockFertilizerData.blendRecipe.name {
            return MockFertilizerData.blendRecipe
        }
        return recipes.first { $0.name == name }
    }

    func logProgress(_ batch: FertilizerBatch, stage: BatchStage, notes: String, complete: Bool) {
        guard let index = batches.firstIndex(where: { $0.id == batch.id }) else { return }
        batches[index].stage = stage
        batches[index].notes = notes
        batches[index].isComplete = complete
        batches[index].progress = complete ? 1 : progressValue(for: stage)
        persistAll()
    }

    func applyReminders() async {
        await notificationService.apply(reminders)
        persistAll()
    }

    func signInAppleSucceeded(name: String, email: String) {
        session.isSignedIn = true
        if session.userName.isEmpty && name.isEmpty == false {
            session.userName = name
        }
        if email.isEmpty == false {
            session.email = email
            profile.email = email
        }
        persistAll()
    }

    private func progressValue(for stage: BatchStage) -> Double {
        switch stage {
        case .collecting: 0.15
        case .fermentation: 0.6
        case .curing: 0.85
        case .ready: 1
        }
    }

    private func gardenPlant(from item: CatalogPlant, room: String, status: PlantHealthStatus) -> GardenPlant {
        GardenPlant(
            id: item.id,
            name: GardenPlantMatcher.visibleGardenName(common: item.name, scientific: item.scientificName),
            scientificName: item.scientificName,
            imageName: item.imageName,
            room: room,
            status: status,
            tags: item.tags,
            suitability: item.suitability,
            care: MockPlantData.defaultCare,
            isSelected: true,
            isWishlisted: false,
            lastWatered: Date(),
            lastWateredKnown: false,
            needsMist: false,
            photoData: nil
        )
    }
}
