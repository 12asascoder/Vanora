import Foundation
import SwiftUI

/// Doctor-facing store kept beside Plant Pot’s `AppModel`.
/// Plants are synced in from the garden; fertiliser / weather / onboarding live in Plant Pot only.
@Observable
final class AppStore {
    var plants: [CareGardenPlant] = []
    var catalog: [CareCatalogPlant] = []
    var profile = ProfileSnapshot(
        name: "",
        email: "",
        dayStreak: 0,
        badgeCount: 0,
        latestWin: "",
        latestWinDetail: "",
        locationName: ""
    )

    let plantsService: PlantsServing
    let doctorService: DoctorService
    let detector: PlantDetectionService
    let speech: SpeechNoteService
    let supabase: SupabaseManager
    let networkMonitor: NetworkMonitor

    init(
        inMemory: Bool = false,
        plantsService: PlantsServing = MockPlantsService(),
        networkMonitor: NetworkMonitor = .shared
    ) {
        self.plantsService = plantsService
        self.networkMonitor = networkMonitor
        doctorService = DoctorService()
        detector = PlantDetectionService()
        speech = SpeechNoteService()
        supabase = SupabaseManager()
        catalog = plantsService.catalog()
        if inMemory {
            plants = plantsService.loadGarden()
            let snap = MockProfileService().snapshot()
            profile = snap
        }
    }

    static var preview: AppStore {
        AppStore(inMemory: true)
    }
}
