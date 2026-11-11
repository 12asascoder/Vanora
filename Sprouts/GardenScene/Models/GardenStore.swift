import Combine
import SwiftUI

/// Runtime state of the garden: plant list (status can change) and current selection.
final class GardenStore: ObservableObject {
    @Published private(set) var plants: [SceneGardenPlant] = []
    @Published var selectedID: String?

    var selected: SceneGardenPlant? { plant(selectedID) }

    var isEmpty: Bool { plants.isEmpty }

    func plant(_ id: String?) -> SceneGardenPlant? {
        guard let id else { return nil }
        return plants.first { $0.id == id }
    }

    func plants(inBed id: String) -> [SceneGardenPlant] {
        plants.filter { $0.bedID == id }.sorted { $0.position.y < $1.position.y }
    }

    var pottedPlants: [SceneGardenPlant] {
        plants.filter(\.potted).sorted { $0.position.y < $1.position.y }
    }

    func toggleSelection(_ id: String) {
        selectedID = (selectedID == id) ? nil : id
    }

    func clearSelection() { selectedID = nil }

    /// Mirrors the app plant collection into scene slots. Empty → empty beds + board.
    func sync(from appPlants: [GardenPlant]) {
        if appPlants.isEmpty {
            plants = []
            selectedID = nil
            return
        }

        let slots = GardenLayout.plants.filter { $0.potted == false }
        plants = appPlants.enumerated().map { index, plant in
            let slot = slots[index % max(slots.count, 1)]
            let status: PlantStatus
            switch plant.status {
            case .healthy: status = .healthy
            case .attention: status = .affected
            }
            return SceneGardenPlant(
                id: plant.id.uuidString,
                name: plant.displayTitle,
                kind: PlantKind.inferred(from: plant.displayTitle),
                status: status,
                position: slot.position,
                scale: slot.scale,
                phase: Double(index) * 0.37,
                bedID: slot.bedID,
                potted: false,
                loopsGrowth: false
            )
        }
        if let selectedID, plants.contains(where: { $0.id == selectedID }) == false {
            self.selectedID = nil
        }
    }

    /// Moves a plant one step along affected → recovering → healthy.
    func giveCare(to id: String) {
        guard let i = plants.firstIndex(where: { $0.id == id }) else { return }
        switch plants[i].status {
        case .affected: plants[i].status = .recovering
        case .recovering: plants[i].status = .healthy
        case .healthy: break
        }
    }
}
