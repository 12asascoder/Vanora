import Foundation
import Observation

/// State and intents for the My Garden screen.
@Observable
final class MyGardenViewModel {
    var ownerName: String
    var plants: [GardenPlant]
    var brew: GardenBrew?
    private(set) var filter: GardenFilter = .all
    private(set) var viewMode: GardenViewMode = .garden
    private(set) var selectedPlantID: GardenPlant.ID?
    /// ID of a newly added plant highlighted with expanding ripple animation.
    var newlyAddedPlantID: GardenPlant.ID?

    var newlyAddedPlant: GardenPlant? {
        guard let newlyAddedPlantID else { return nil }
        return plants.first { $0.id == newlyAddedPlantID }
    }

    var hasNewlyAddedIndoorPlant: Bool {
        guard let newlyAddedPlant else { return false }
        return !newlyAddedPlant.isOutdoors && !newlyAddedPlant.isInClinic
    }

    func clearNewlyAdded() {
        newlyAddedPlantID = nil
    }

    init(
        ownerName: String = "Riya",
        plants: [GardenPlant] = GardenPlant.samples,
        brew: GardenBrew? = .bananaPeelTea
    ) {
        self.ownerName = ownerName
        self.plants = plants
        self.brew = brew
    }

    // MARK: - Derived state

    var title: String { "\(ownerName)’s garden" }

    var isEmpty: Bool { plants.isEmpty }

    var selectedPlant: GardenPlant? {
        plants.first { $0.id == selectedPlantID }
    }

    var listedPlants: [GardenPlant] {
        plants.filter { filter.includes($0.health) }
    }

    var showsFilters: Bool { plants.count > 1 }

    /// Tags show their status line once a filter narrows the garden down.
    var showsTagDetails: Bool { filter != .all }

    var showsLegend: Bool {
        !isEmpty && viewMode == .garden && selectedPlant == nil
    }

    /// Fertiliser brew tag stays off until a dedicated station interaction is added.
    var showsBrewTag: Bool { false }

    var filterChips: [GardenFilterChip] {
        let total = plants.count
        var chips = [
            GardenFilterChip(
                id: "all", filter: .all, title: "All", health: nil,
                accessibilityLabel: "All plants, \(total)"
            )
        ]
        for health in PlantHealth.allCases {
            let amount = count(of: health)
            chips.append(
                GardenFilterChip(
                    id: health.rawValue, filter: .only(health), title: "\(amount)", health: health,
                    accessibilityLabel: "\(health.title), \(amount)"
                )
            )
        }
        return chips
    }

    func count(of health: PlantHealth) -> Int {
        plants.filter { $0.health == health }.count
    }

    /// Name tags stay hidden until the user taps that plant’s bed.
    func showsTag(for plant: GardenPlant) -> Bool {
        viewMode == .garden
            && selectedPlantID == plant.id
            && filter.includes(plant.health)
    }

    // MARK: - Intents

    func select(_ plant: GardenPlant) {
        selectedPlantID = plant.id
        viewMode = .garden
    }

    func clearSelection() {
        selectedPlantID = nil
    }

    func apply(_ newFilter: GardenFilter) {
        filter = newFilter
        selectedPlantID = nil
    }

    func show(_ mode: GardenViewMode) {
        viewMode = mode
        if mode == .list {
            selectedPlantID = nil
        }
    }
}
