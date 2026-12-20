import Foundation

// MARK: - Plants and wishlist

extension AppModel {
    /// Plants the user can add right now, ranked for their goals, spaces, sun and this week's weather.
    var recommendations: [Recommendation] {
        PlantCatalog.recommendations(goals: goals, spaces: spaces, sun: sun, weather: weather)
    }

    /// Where a plant from setup goes when added straight from "Plants for you".
    var defaultPlacement: PlantPlacement {
        let order: [GrowSpace] = [.balcony, .terrace, .outdoor, .indoor]
        return order.first { spaces.contains($0) }?.placement ?? .balcony
    }

    func isInGarden(catalogID: String) -> Bool {
        plants.contains { $0.catalogID == catalogID }
    }

    /// Adds a plant to My Garden in the next free slot. When every bed is taken, two new beds
    /// are added below the others, so this always succeeds.
    @discardableResult
    func addPlant(_ catalog: CatalogPlant, placement: PlantPlacement, spotName: String? = nil) -> GardenPlant {
        let name = spotName?.trimmingCharacters(in: .whitespacesAndNewlines)
        let spot = (name?.isEmpty == false ? name : nil) ?? placement.title
        let plant = GardenSlots.makePlant(from: catalog, placement: placement, spotName: spot, existing: plants)
        garden.plants.append(plant)
        garden.newlyAddedPlantID = plant.id
        wishlist.removeAll { $0 == catalog.id }
        if placement == .custom, !customSpaces.contains(spot) {
            customSpaces.append(spot)
        }
        save()
        rescheduleReminders()
        return plant
    }

    /// Removes the most recently added plant of a catalogue entry (used when un-adding a suggestion).
    func removeLatestPlant(catalogID: String) {
        guard let index = garden.plants.lastIndex(where: { $0.catalogID == catalogID }) else {
            return
        }
        garden.plants.remove(at: index)
        save()
        rescheduleReminders()
    }

    /// Marks a plant as watered now. Next due date is tomorrow (daily cadence).
    func water(_ plantID: String) {
        guard let index = garden.plants.firstIndex(where: { $0.id == plantID }) else {
            return
        }
        let previous = garden.plants[index].lastWatered
        garden.plants[index].waterEveryDays = 1
        garden.plants[index].lastWatered = .now
        if garden.plants[index].health == .needsCare {
            garden.plants[index].health = .thriving
        }

        let today = Self.dayKey()
        let taskID = "water-\(plantID)"
        let task = CareTask(
            id: taskID,
            kind: .water(plantID: plantID),
            title: "Water \(garden.plants[index].name)",
            subtitle: "\(garden.plants[index].spot) · due every day",
            artName: garden.plants[index].gardenArtName,
            symbol: "drop"
        )
        if !completedTasks.contains(where: { $0.day == today && $0.task.id == taskID }) {
            completedTasks.append(CompletedTask(day: today, task: task, previousWatering: previous))
        }
        updateStreak()
        save()
        rescheduleReminders()
    }

    /// Takes a plant out of the garden, freeing its slot.
    func removePlant(_ plantID: String) {
        garden.clearSelection()
        garden.plants.removeAll { $0.id == plantID }
        save()
        rescheduleReminders()
    }

    /// Renames a garden plant (used when Doctor confirms identity).
    func renamePlant(_ plantID: String, to rawName: String) {
        let name = rawName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard name.isEmpty == false,
              let index = garden.plants.firstIndex(where: { $0.id == plantID }) else {
            return
        }
        garden.plants[index].name = name
        save()
    }

    /// Best garden match for a diagnosed / detected name.
    func matchPlant(named rawName: String) -> GardenPlant? {
        let names = [PlantIdentityAliases.canonicalName(from: rawName), rawName]
            .compactMap { $0 }
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.isEmpty == false }
        for raw in names {
            let needle = raw.lowercased()
            if let exact = plants.first(where: { $0.name.lowercased() == needle }) {
                return exact
            }
            if let fuzzy = plants.first(where: {
                let hay = $0.name.lowercased()
                return hay.contains(needle) || needle.contains(hay)
            }) {
                return fuzzy
            }
        }
        return nil
    }

    /// Adds a diagnosed plant into My Garden, or returns an existing name match.
    @discardableResult
    func addDiagnosedPlant(named rawName: String) -> GardenPlant? {
        let name = CareGardenPlantMatcher.gardenName(from: rawName)
        if var existing = matchPlant(named: name) ?? matchPlant(named: rawName) {
            if existing.health == .thriving {
                existing.health = .needsCare
                if let index = garden.plants.firstIndex(where: { $0.id == existing.id }) {
                    garden.plants[index] = existing
                    save()
                }
            }
            return existing
        }
        guard let catalog = Self.catalogMatch(named: name) ?? Self.catalogMatch(named: rawName) else {
            return nil
        }
        var plant = addPlant(catalog, placement: defaultPlacement)
        if let index = garden.plants.firstIndex(where: { $0.id == plant.id }) {
            garden.plants[index].health = .needsCare
            plant = garden.plants[index]
            save()
        }
        return plant
    }

    /// Moves a plant into the clinic for a recovery plan.
    func beginClinic(plantID: String, day: Int = 1) {
        guard let index = garden.plants.firstIndex(where: { $0.id == plantID }) else {
            return
        }
        var plant = garden.plants[index]
        if plant.homeSpot == nil {
            plant.homeSpot = plant.spot
            plant.homeBase = plant.base
            plant.homeTagY = plant.tagY
            plant.homeScale = plant.scale
            plant.homeIsPotted = plant.isPotted
        }
        plant.health = .recovering
        plant.clinicDay = max(day, 1)
        plant.spot = "Plant clinic"
        plant.base = GardenSlots.clinic
        plant.scale = GardenSlots.clinicScale
        plant.tagY = GardenSlots.clinicTagY
        plant.isPotted = true
        garden.plants[index] = plant
        save()
    }

    /// Moves plants saved while the clinic stood somewhere else (at the bottom of the garden, or
    /// an earlier spot beside the cottage) into the current clinic stall. Their home bed is kept,
    /// so they still return to it after recovery.
    func relocateClinicPatients() {
        let clinic = GardenSlots.clinic
        var changed = false
        for index in garden.plants.indices where garden.plants[index].isInClinic {
            let base = garden.plants[index].base
            if abs(base.xUnits - clinic.xUnits) < 0.01, abs(base.yUnits - clinic.yUnits) < 0.01 {
                continue
            }
            garden.plants[index].base = GardenSlots.clinic
            garden.plants[index].scale = GardenSlots.clinicScale
            garden.plants[index].tagY = GardenSlots.clinicTagY
            changed = true
        }
        if changed {
            save()
        }
    }

    /// Keeps clinic day in step with the Doctor recovery track.
    func updateClinicDay(plantID: String, day: Int) {
        guard let index = garden.plants.firstIndex(where: { $0.id == plantID }) else {
            return
        }
        garden.plants[index].health = .recovering
        garden.plants[index].clinicDay = max(day, 1)
        if garden.plants[index].spot != "Plant clinic" {
            beginClinic(plantID: plantID, day: day)
            return
        }
        save()
    }

    /// Marks the plant healthy again and returns it to its home spot.
    func completeClinic(plantID: String) {
        guard let index = garden.plants.firstIndex(where: { $0.id == plantID }) else {
            return
        }
        var plant = garden.plants[index]
        plant.health = .thriving
        plant.clinicDay = nil
        if let spot = plant.homeSpot {
            plant.spot = spot
        }
        if let base = plant.homeBase {
            plant.base = base
        }
        if let tagY = plant.homeTagY {
            plant.tagY = tagY
        }
        if let scale = plant.homeScale {
            plant.scale = scale
        }
        if let isPotted = plant.homeIsPotted {
            plant.isPotted = isPotted
        }
        plant.homeSpot = nil
        plant.homeBase = nil
        plant.homeTagY = nil
        plant.homeScale = nil
        plant.homeIsPotted = nil
        garden.plants[index] = plant
        save()
    }

    /// Completes clinic by garden id, or falls back to a name match.
    func completeClinic(plantID: String?, plantName: String) {
        if let plantID, plants.contains(where: { $0.id == plantID }) {
            completeClinic(plantID: plantID)
            return
        }
        if let match = matchPlant(named: plantName) {
            completeClinic(plantID: match.id)
        }
    }

    private static func catalogMatch(named rawName: String) -> CatalogPlant? {
        let aliased = PlantIdentityAliases.canonicalName(from: rawName) ?? rawName
        let needle = aliased.lowercased()
            .replacingOccurrences(of: "_", with: " ")
            .replacingOccurrences(of: "-", with: " ")
            .split(whereSeparator: \.isWhitespace)
            .joined(separator: " ")
        guard needle.isEmpty == false else {
            return nil
        }
        if let exact = PlantCatalog.all.first(where: { $0.name.lowercased() == needle }) {
            return exact
        }
        if let fuzzy = PlantCatalog.all.first(where: {
            let hay = $0.name.lowercased()
            return hay.contains(needle) || needle.contains(hay)
        }) {
            return fuzzy
        }
        return PlantCatalog.search(aliased).first
    }

    func isWishlisted(_ catalogID: String) -> Bool {
        wishlist.contains(catalogID)
    }

    func toggleWishlist(_ catalogID: String) {
        if isWishlisted(catalogID) {
            wishlist.removeAll { $0 == catalogID }
        } else {
            wishlist.append(catalogID)
        }
        save()
    }

    var wishlistPlants: [CatalogPlant] {
        wishlist.compactMap(PlantCatalog.plant)
    }

    // MARK: - Spaces

    /// Every named spot with how many plants live there, for Location & spaces.
    var spaceSummaries: [SpaceSummary] {
        var counts: [String: Int] = [:]
        for plant in plants {
            counts[plant.spot, default: 0] += 1
        }
        let named = Set(counts.keys).union(customSpaces)
        return named.sorted().map { SpaceSummary(name: $0, plantCount: counts[$0] ?? 0) }
    }

    func addSpace(named name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !customSpaces.contains(trimmed) else {
            return
        }
        customSpaces.append(trimmed)
        save()
    }
}

/// A place in the home and how many plants live there.
struct SpaceSummary: Identifiable, Hashable {
    let name: String
    let plantCount: Int

    var id: String { name }

    var symbol: String {
        let lower = name.lowercased()
        if lower.contains("clinic") {
            return "cross.case"
        }
        if lower.contains("balcony") || lower.contains("terrace") || lower.contains("garden") {
            return "sun.max"
        }
        return "house"
    }
}
