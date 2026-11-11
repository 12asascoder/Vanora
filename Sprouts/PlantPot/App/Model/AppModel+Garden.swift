import Foundation

// MARK: - Plants and wishlist

extension AppModel {
    /// Plants the user can add right now, ranked for their goals, spaces and sun.
    var recommendations: [Recommendation] {
        PlantCatalog.recommendations(goals: goals, spaces: spaces, sun: sun)
    }

    /// Where a plant from setup goes when added straight from "Plants for you".
    var defaultPlacement: PlantPlacement {
        let order: [GrowSpace] = [.balcony, .terrace, .outdoor, .indoor]
        return order.first { spaces.contains($0) }?.placement ?? .balcony
    }

    func isInGarden(catalogID: String) -> Bool {
        plants.contains { $0.catalogID == catalogID }
    }

    /// Adds a plant to My Garden in the next free slot. Returns nil if the garden is full.
    @discardableResult
    func addPlant(_ catalog: CatalogPlant, placement: PlantPlacement, spotName: String? = nil) -> GardenPlant? {
        let name = spotName?.trimmingCharacters(in: .whitespacesAndNewlines)
        let spot = (name?.isEmpty == false ? name : nil) ?? placement.title
        let made = GardenSlots.makePlant(from: catalog, placement: placement, spotName: spot, existing: plants)
        guard let plant = made else {
            return nil
        }
        garden.plants.append(plant)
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

    /// Marks a plant as watered now.
    func water(_ plantID: String) {
        guard let index = garden.plants.firstIndex(where: { $0.id == plantID }) else {
            return
        }
        garden.plants[index].lastWatered = .now
        if garden.plants[index].health == .needsCare {
            garden.plants[index].health = .thriving
        }
        save()
    }

    /// Takes a plant out of the garden, freeing its slot.
    func removePlant(_ plantID: String) {
        garden.clearSelection()
        garden.plants.removeAll { $0.id == plantID }
        save()
        rescheduleReminders()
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
