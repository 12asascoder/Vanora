import Foundation
import Observation

/// Everything the app remembers about the user and their garden.
///
/// My Garden, Home, Fertiliser and Profile all read from this one model, so a plant added
/// anywhere appears everywhere, and only plants the user adds are ever shown.
@Observable
final class AppModel {
    var profile: UserProfile
    var preferences: CarePreferences
    var reminders: ReminderSettings
    var weather: WeatherSnapshot?
    var goals: Set<GrowGoal>
    var spaces: Set<GrowSpace>
    var sun: SunAmount
    var customSpaces: [String]
    var wishlist: [String]
    var hasCompletedOnboarding: Bool
    var streakDays: Set<String>
    var completedTasks: [CompletedTask]
    var lastBackup: Date?

    /// The user's own plants, shown in My Garden.
    let garden: MyGardenViewModel
    /// Tested recipes and the user's batches.
    let fertiliser: FertiliserStore

    private let storageURL: URL?

    init(storageURL: URL? = AppModel.defaultStorageURL) {
        self.storageURL = storageURL
        let saved = storageURL.flatMap(Self.load(from:))
        profile = saved?.profile ?? UserProfile()
        preferences = saved?.preferences ?? CarePreferences()
        reminders = saved?.reminders ?? ReminderSettings()
        weather = saved?.weather
        goals = saved?.goals ?? [.air, .edible]
        spaces = saved?.spaces ?? [.outdoor]
        sun = saved?.sun ?? .partial
        customSpaces = saved?.customSpaces ?? []
        wishlist = saved?.wishlist ?? []
        hasCompletedOnboarding = saved?.hasCompletedOnboarding ?? false
        streakDays = saved?.streakDays ?? []
        completedTasks = saved?.completedTasks ?? []
        lastBackup = saved?.lastBackup
        garden = MyGardenViewModel(ownerName: saved?.profile.name ?? "", plants: saved?.plants ?? [], brew: nil)
        fertiliser = FertiliserStore(batches: saved?.batches ?? [])
        syncGarden()
        normalizeDailyWatering()
        relocateClinicPatients()
        fertiliser.onChange = { [weak self] in
            self?.save()
        }
    }

    // MARK: - Shared derived state

    var plants: [GardenPlant] { garden.plants }

    var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        if hour < 12 {
            return "Good morning"
        }
        return hour < 17 ? "Good afternoon" : "Good evening"
    }

    var dateLine: String {
        Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide))
    }

    /// Temperature in the user's preferred unit.
    static func formattedTemperature(_ celsius: Double, usesCelsius: Bool) -> String {
        let value = usesCelsius ? celsius : celsius * 9 / 5 + 32
        let unit = usesCelsius ? "°C" : "°F"
        return "\(Int(value.rounded()))\(unit)"
    }

    /// Temperature in the user's preferred unit.
    func temperatureText(_ celsius: Double) -> String {
        Self.formattedTemperature(celsius, usesCelsius: preferences.usesCelsius)
    }

    /// Keeps My Garden's name and brewing tag in step with the rest of the app.
    func syncGarden() {
        garden.ownerName = profile.name
        if let batch = fertiliser.activeBatches.first, let recipe = fertiliser.recipe(batch.recipeID) {
            garden.brew = GardenBrew(
                name: recipe.name,
                status: fertiliser.nextAction(for: batch),
                tagPoint: GardenStations.brewTag
            )
        } else {
            garden.brew = nil
        }
    }

    /// Migrates older multi-day intervals so every plant is on the daily watering cadence.
    func normalizeDailyWatering() {
        var changed = false
        for index in garden.plants.indices where garden.plants[index].waterEveryDays != 1 {
            garden.plants[index].waterEveryDays = 1
            changed = true
        }
        if changed {
            save()
            rescheduleReminders()
        }
    }

    // MARK: - Profile intents

    func updateName(_ name: String) {
        profile.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        save()
    }

    func updateGardenerGender(_ gender: GardenerGender) {
        profile.gardenerGender = gender
        save()
    }

    func setPlace(_ place: ResolvedPlace) {
        profile.city = place.city
        profile.region = place.region
        profile.latitude = place.latitude
        profile.longitude = place.longitude
        weather = nil  // never show the previous city's numbers under the new name
        save()
        Task {
            await refreshWeather(force: true)
        }
    }

    func signedIn(userID: String, name: String?, email: String?) {
        profile.appleUserID = userID
        if let email {
            profile.email = email
        }
        if let name, !name.isEmpty, profile.name.isEmpty {
            profile.name = name
        }
        lastBackup = .now
        save()
    }

    func signOut() {
        profile.appleUserID = nil
        save()
    }

    func completeOnboarding() {
        hasCompletedOnboarding = true
        save()
        rescheduleReminders()
    }

    /// Clears everything and returns to the first launch.
    func eraseEverything() {
        profile = UserProfile()
        preferences = CarePreferences()
        reminders = ReminderSettings()
        weather = nil
        goals = [.air, .edible]
        spaces = [.outdoor]
        sun = .partial
        customSpaces = []
        wishlist = []
        streakDays = []
        completedTasks = []
        lastBackup = nil
        garden.plants = []
        fertiliser.removeAllBatches()
        hasCompletedOnboarding = false
        save()
        rescheduleReminders()
    }

    // MARK: - Services

    @MainActor
    /// Fetches the weather, retrying a couple of times on a flaky network. True when weather is available.
    @discardableResult
    func refreshWeather(force: Bool = false) async -> Bool {
        guard let latitude = profile.latitude, let longitude = profile.longitude else {
            return weather != nil
        }
        // Re-fetch when the cache is old, or lacks a WMO code (garden atmosphere) or the week's range (plant fit).
        if !force, let weather, weather.updated.timeIntervalSinceNow > -3600, weather.weatherCode != nil,
           weather.weekLow != nil {
            return true
        }
        for attempt in 0..<3 {
            if let fresh = try? await WeatherService.snapshot(latitude: latitude, longitude: longitude) {
                weather = fresh
                save()
                return true
            }
            try? await Task.sleep(for: .seconds(1.5 * Double(attempt + 1)))
        }
        return weather != nil
    }

    func rescheduleReminders() {
        let settings = reminders
        let count = plants.count
        Task {
            await ReminderScheduler.update(settings: settings, plantCount: count)
        }
    }

    // MARK: - Persistence

    func save() {
        syncGarden()
        guard let storageURL else {
            return
        }
        let snapshot = AppSnapshot(
            profile: profile, preferences: preferences, reminders: reminders, weather: weather,
            goals: goals, spaces: spaces, sun: sun, customSpaces: customSpaces, wishlist: wishlist,
            hasCompletedOnboarding: hasCompletedOnboarding, streakDays: streakDays,
            completedTasks: completedTasks, lastBackup: lastBackup,
            plants: garden.plants, batches: fertiliser.batches
        )
        if let data = try? JSONEncoder().encode(snapshot) {
            try? data.write(to: storageURL, options: .atomic)
        }
        publishWidget()
    }

    static var defaultStorageURL: URL? {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?
            .appendingPathComponent("plantpot-garden.json")
    }

    private static func load(from url: URL) -> AppSnapshot? {
        guard let data = try? Data(contentsOf: url) else {
            return nil
        }
        return try? JSONDecoder().decode(AppSnapshot.self, from: data)
    }
}

// MARK: - Saved state

/// What is written to disk.
struct AppSnapshot: Codable {
    var profile: UserProfile
    var preferences: CarePreferences
    var reminders: ReminderSettings
    var weather: WeatherSnapshot?
    var goals: Set<GrowGoal>
    var spaces: Set<GrowSpace>
    var sun: SunAmount
    var customSpaces: [String]
    var wishlist: [String]
    var hasCompletedOnboarding: Bool
    var streakDays: Set<String>
    var completedTasks: [CompletedTask]
    var lastBackup: Date?
    var plants: [GardenPlant]
    var batches: [FertiliserBatch]
}

/// A task ticked off on a given day, so it stays visible as done.
struct CompletedTask: Codable, Hashable, Sendable {
    let day: String
    let task: CareTask
    /// Watering date before this task, so un-ticking can undo it.
    var previousWatering: Date?
}
