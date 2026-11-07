import Combine
import SwiftUI

/// Runtime state of the garden: plant list (status can change) and current selection.
final class GardenStore: ObservableObject {
    @Published private(set) var plants: [SceneGardenPlant] = GardenLayout.plants
    @Published var selectedID: String?

    var selected: SceneGardenPlant? { plant(selectedID) }

    func plant(_ id: String?) -> SceneGardenPlant? {
        guard let id else { return nil }
        return plants.first { $0.id == id }
    }

    func toggleSelection(_ id: String) {
        selectedID = (selectedID == id) ? nil : id
    }

    func clearSelection() { selectedID = nil }

    /// Moves a plant one step along affected → recovering → healthy.
    func giveCare(to id: String) {
        guard let i = plants.firstIndex(where: { $0.id == id }) else { return }
        switch plants[i].status {
        case .affected:   plants[i].status = .recovering
        case .recovering: plants[i].status = .healthy
        case .healthy:    break
        }
    }
}
