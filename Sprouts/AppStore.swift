import Foundation
import SwiftData
import SwiftUI

@Observable
final class AppStore {
    var session = AuthSessionModel()
    var plants: [GardenPlant] = []
    var catalog: [CatalogPlant] = []
    var ingredients: [KitchenIngredient] = []
    var recipes: [CatalogFertilizerRecipe] = []
    var batches: [FertilizerBatch] = []
    var reminders = ReminderPreferences(
        isEnabled: true,
        hour: 9,
        minute: 0,
        eveningHour: 18,
        eveningMinute: 0,
        wateringOn: true,
        fertilizingOn: false,
        generalCareOn: true,
        recoveryCheckInsOn: true,
        weatherAlertsOn: true
    )
    var hapticsEnabled = true
    var gardenAnimationsEnabled = true
    var profile = ProfileSnapshot(
        name: "",
        email: "",
        dayStreak: 0,
        badgeCount: 0,
        latestWin: "Week of care",
        latestWinDetail: "4 days of showing up for your buddies.",
        locationName: "Chennai, IN"
    )
    var selectedPurposes: [PlantPurpose] = [.airQuality, .decorative]
    var selectedSpaces: [GrowSpace] = [.indoor, .balcony]
    var loadError: String?
    var isSaving = false
    var fontScale: Double = 1.0

    let plantsService: PlantsServing
    let fertilizerService: FertilizerServing
    let profileService: ProfileServing
    let doctorService: DoctorService
    let taskService: TaskServing
    let locationService: LocationService
    let notificationService: NotificationService
    let supabase: SupabaseManager
    let detector: PlantDetectionService
    let speech: SpeechNoteService
    let networkMonitor: NetworkMonitor

    var modelContext: ModelContext?

    init(
        inMemory: Bool = false,
        plantsService: PlantsServing = MockPlantsService(),
        fertilizerService: FertilizerServing = MockFertilizerService(),
        profileService: ProfileServing = MockProfileService(),
        taskService: TaskServing = TaskService(),
        networkMonitor: NetworkMonitor = .shared
    ) {
        self.plantsService = plantsService
        self.fertilizerService = fertilizerService
        self.profileService = profileService
        self.taskService = taskService
        self.networkMonitor = networkMonitor
        doctorService = DoctorService()
        locationService = LocationService()
        notificationService = NotificationService()
        supabase = SupabaseManager()
        detector = PlantDetectionService()
        speech = SpeechNoteService()
        catalog = plantsService.catalog()
        recipes = fertilizerService.recipes()
        if inMemory {
            bootstrapPreview()
        }
    }

    func attach(context: ModelContext) {
        self.modelContext = context
        loadPersisted()
        restorePlace()
        networkMonitor.start()
    }

    func bootstrapNetwork() async {
        networkMonitor.start()
        await SproutHTTPClient.shared.wakeBackend()
        await locationService.startIfNeeded()
        await resolveGenericPlantNames()
    }

    func syncPlaceFromLocation() {
        if let place = locationService.place {
            profile.locationName = place.displayName
        }
        persistAll()
    }

    func restorePlace() {
        guard let place = locationService.place, place.hasCoordinates else {
            return
        }
        locationService.restore(place: place)
    }

    var healthyCount: Int { plants.filter { $0.status == .healthy }.count }
    var attentionCount: Int { plants.filter { $0.status == .attention }.count }
    var wishlist: [GardenPlant] { plants.filter(\.isWishlisted) + catalogWishlist }
    var catalogWishlist: [GardenPlant] { [] }

    var greetingName: String {
        let trimmed = session.userName.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return "there" }
        return trimmed
    }

    func matchesWaiting() -> Int {
        plantsService.recommended(purposes: selectedPurposes, spaces: selectedSpaces).count
    }
}

extension AppStore {
    func bootstrapPreview() {
        let snap = profileService.snapshot()
        profile = snap
        session.userName = snap.name
        session.email = snap.email
        session.hasCompletedOnboarding = true
        session.hasLeftSplash = true
        session.isSignedIn = true
        plants = plantsService.loadGarden()
        ingredients = fertilizerService.ingredients()
        batches = fertilizerService.starterBatches()
        profile.dayStreak = 4
        profile.badgeCount = 78
    }

    static var preview: AppStore {
        AppStore(inMemory: true)
    }
}
