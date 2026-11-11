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

    var eyebrow: String {
        switch plants.count {
        case 0:
            return "Ready to plant"
        case 1:
            return "1 plant · growing well"
        default:
            let due = count(of: .needsCare)
            if due == 0 {
                return "\(plants.count) plants · all happy today"
            }
            return "\(plants.count) plants · \(due) need care today"
        }
    }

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

    var showsBrewTag: Bool {
        brew != nil && !isEmpty && viewMode == .garden
    }

    var filterChips: [GardenFilterChip] {
        let total = plants.count
        var chips = [
            GardenFilterChip(
                id: "all", filter: .all, title: "All \(total)", health: nil,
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

    func showsTag(for plant: GardenPlant) -> Bool {
        viewMode == .garden && filter.includes(plant.health)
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
