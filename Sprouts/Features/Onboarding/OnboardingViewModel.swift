import Foundation
import UIKit

enum OnboardingStep: Hashable {
    case welcome
    case name
    case features
    case location
    case proceed
    case purpose
    case space
    case recommended
    case onboardChoice
    case identified
    case find
    case keep
}

enum ProceedMode {
    case setPlants
    case onboardPlants

    var title: String {
        switch self {
        case .setPlants: "Plant something new"
        case .onboardPlants: "Add plants I already have"
        }
    }

    var subtitle: String {
        switch self {
        case .setPlants: "Discover plants that suit your space, weather and goals."
        case .onboardPlants: "Bring your existing plants into your garden with a photo or search."
        }
    }

    var imageName: String {
        switch self {
        case .setPlants: "SetPlantsImage"
        case .onboardPlants: "OnboardPlantsImage"
        }
    }
}

@Observable
final class OnboardingViewModel {
    var step: OnboardingStep = .welcome
    var featurePage = 0
    var name: String = ""
    var proceedMode: ProceedMode = .setPlants
    var purposes: [PlantPurpose] = []
    var spaces: [GrowSpace] = []
    var selectedCatalog: Set<UUID> = []
    var wishlistedCatalog: Set<UUID> = []
    var identifiedPlant: CatalogPlant?
    var identifiedPhoto: UIImage?
    var matchPercent: Int = 96
    var pendingPlants: [PendingPlant] = []
    var pendingIndex = 0
    var keepRoom: String = ""
    var customRoom: String = ""
    var isCustomRoom = false
    var keepReturnStep: OnboardingStep = .find

    let features: [FeatureSlide] = [
        FeatureSlide(
            eyebrow: "DAILY CARE · 1 OF 3",
            title: "Grow with daily care.",
            body: "",
            callout: "Aloe vera · Watered · next on Sunday"
        ),
        FeatureSlide(
            eyebrow: "CARE PLANS · 2 OF 3",
            title: "A routine for every plant.",
            body: "",
            callout: "Rain tomorrow · we'll skip watering"
        ),
        FeatureSlide(
            eyebrow: "YOUR GARDEN IS WAITING",
            title: "Ready to grow your own garden?",
            body: "",
            callout: nil
        )
    ]

    struct FeatureSlide: Identifiable, Hashable {
        var id: String { title }
        var eyebrow: String
        var title: String
        var body: String
        var callout: String?
    }

    var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var canContinueName: Bool {
        trimmedName.isEmpty == false
    }

    var canContinueSpaces: Bool {
        spaces.isEmpty == false
    }

    var canFindPlants: Bool {
        purposes.isEmpty == false
    }

    var canContinueKeep: Bool {
        if isCustomRoom {
            return customRoom.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
        }
        return keepRoom.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
    }

    var identifiedTitle: String {
        guard let plant = identifiedPlant else { return "" }
        if plant.name == "Monstera" { return "Monstera Deliciosa" }
        return GardenPlantMatcher.visibleGardenName(
            common: plant.name,
            scientific: plant.scientificName
        )
    }

    func togglePurpose(_ purpose: PlantPurpose) {
        if let index = purposes.firstIndex(of: purpose) {
            purposes.remove(at: index)
        } else {
            purposes.append(purpose)
        }
    }

    func toggleSpace(_ space: GrowSpace) {
        if let index = spaces.firstIndex(of: space) {
            spaces.remove(at: index)
        } else {
            spaces.append(space)
        }
    }

    func toggleCatalog(_ id: UUID) {
        if selectedCatalog.contains(id) {
            selectedCatalog.remove(id)
        } else {
            selectedCatalog.insert(id)
        }
    }

    func toggleWishlist(_ id: UUID) {
        if wishlistedCatalog.contains(id) {
            wishlistedCatalog.remove(id)
        } else {
            wishlistedCatalog.insert(id)
        }
    }

    struct PendingPlant {
        var catalog: CatalogPlant
        var photo: UIImage?
        var percent: Int
    }

    var pendingLabel: String? {
        guard pendingPlants.count > 1 else {
            return nil
        }
        return "Plant \(pendingIndex + 1) of \(pendingPlants.count)"
    }

    func startPending(_ items: [PendingPlant]) {
        pendingPlants = items
        pendingIndex = 0
        showCurrentPending()
    }

    func showCurrentPending() {
        guard pendingIndex < pendingPlants.count else {
            return
        }
        let item = pendingPlants[pendingIndex]
        identifiedPlant = item.catalog
        identifiedPhoto = item.photo
        matchPercent = item.percent
        step = .identified
    }

    func advancePending() -> Bool {
        pendingIndex += 1
        if pendingIndex < pendingPlants.count {
            showCurrentPending()
            return true
        }
        pendingPlants = []
        pendingIndex = 0
        return false
    }

    var keepRoomValue: String {
        if isCustomRoom {
            let trimmed = customRoom.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? "Home" : trimmed
        }
        return keepRoom
    }
}
