import Foundation
import SwiftUI

@Observable
@MainActor
final class HomeViewModel {
    var state: HomeLoadState = .idle
    var today: TodayTasks?
    var soilTask: CareTask?
    var movePlant: CarePlantDay?
    var lightSpaceId: String?
    var actingTaskId: String?

    private let store: AppStore
    private let tasks: TaskServing
    private var seenTaskIds: Set<String> = []
    private var lastRefresh: Date?

    init(store: AppStore, tasks: TaskServing? = nil) {
        self.store = store
        self.tasks = tasks ?? store.taskService
        today = Self.loadCache()
        if today != nil {
            state = .ready
        }
    }

    var streak: Int {
        today?.currentStreak ?? store.profile.dayStreak
    }

    var week: [Bool] {
        if let week = today?.week, week.count == 7 {
            return week
        }
        return Array(repeating: false, count: 7)
    }

    var tasksLeft: Int {
        today?.tasksLeft ?? 0
    }

    var summaryText: String {
        today?.summaryText ?? "Open Home to load today's care."
    }

    var lightPromptSpace: CareSpace? {
        guard let lightSpaceId else { return nil }
        return today?.spaces.first(where: { $0.id == lightSpaceId })
    }

    func card(for plant: GardenPlant) -> CarePlantDay? {
        today?.plants.first(where: { $0.plantId == plant.id.uuidString.lowercased() })
            ?? today?.plants.first(where: { $0.plantId.caseInsensitiveCompare(plant.id.uuidString) == .orderedSame })
            ?? today?.plants.first(where: { $0.name == plant.name || $0.name == plant.displayTitle })
    }

    func refresh(userInitiated: Bool = false) async {
        if store.plants.isEmpty {
            state = .empty
            today = nil
            return
        }
        if userInitiated == false, let lastRefresh, Date().timeIntervalSince(lastRefresh) < 2 {
            return
        }
        if userInitiated || today == nil {
            state = .loading
        }
        do {
            let token = await store.supabase.currentToken()
            let snapshot = try await tasks.generate(body: makeBody(), token: token)
            apply(snapshot)
            state = .ready
            lastRefresh = Date()
        } catch {
            applyLoadError(error, keepCache: userInitiated == false)
        }
    }

    func tapAction(plant: GardenPlant) {
        guard let card = card(for: plant), let task = card.topTask else { return }
        if task.type == "water" && card.needsSoilCheck {
            soilTask = task
            return
        }
        if task.type == "move" {
            movePlant = card
            return
        }
        Task { await complete(task) }
    }

    func confirmWater() async {
        guard let soilTask else { return }
        self.soilTask = nil
        await complete(soilTask)
    }

    func declineWater() async {
        guard let soilTask else { return }
        self.soilTask = nil
        await snooze(soilTask, days: 1)
    }

    func chooseSpace(_ space: CareSpace) async {
        guard let movePlant else { return }
        self.movePlant = nil
        await run {
            try await self.tasks.movePlant(
                plantId: movePlant.plantId,
                spaceId: space.id,
                token: await self.store.supabase.currentToken()
            )
        }
    }

    func saveLight(level: String, sun: Bool) async {
        guard let lightSpaceId else { return }
        self.lightSpaceId = nil
        await run {
            try await self.tasks.setLight(
                spaceId: lightSpaceId,
                light: level,
                sun: sun,
                token: await self.store.supabase.currentToken()
            )
        }
    }

    func complete(_ task: CareTask) async {
        actingTaskId = task.id
        await run {
            try await self.tasks.complete(
                taskId: task.id,
                token: await self.store.supabase.currentToken()
            )
        }
        if state == .ready, task.type == "water" {
            markLocalWater(task.plantId)
        }
        actingTaskId = nil
    }

    private func markLocalWater(_ plantId: String) {
        guard let plant = store.plants.first(where: {
            $0.id.uuidString.caseInsensitiveCompare(plantId) == .orderedSame
        }) else {
            return
        }
        store.water(plant)
    }

    func snooze(_ task: CareTask, days: Int) async {
        await run {
            try await self.tasks.snooze(
                taskId: task.id,
                days: days,
                token: await self.store.supabase.currentToken()
            )
        }
    }

    private func run(_ work: @escaping () async throws -> TodayTasks) async {
        do {
            let snapshot = try await work()
            withAnimation(.easeInOut(duration: 0.25)) {
                apply(snapshot)
            }
            state = .ready
        } catch {
            applyLoadError(error, keepCache: false)
        }
    }

    private func promptLightIfNeeded(_ snapshot: TodayTasks) {
        if let plant = snapshot.plants.first(where: { $0.needsLightInfo }),
           let spaceId = plant.spaceId {
            lightSpaceId = spaceId
        }
    }

    private func notifyNewTasks(_ snapshot: TodayTasks) {
        let ids = snapshot.plants.compactMap(\.topTask)
        for task in ids where seenTaskIds.contains(task.id) == false {
            seenTaskIds.insert(task.id)
            let plant = snapshot.plants.first(where: { $0.plantId == task.plantId })
            Task {
                await store.notificationService.scheduleTask(
                    id: task.id,
                    title: plant?.buttonTitle ?? "Plant care",
                    body: plant?.statusLine ?? "A plant needs you today.",
                    hour: store.reminders.hour,
                    minute: store.reminders.minute
                )
            }
        }
    }

    private func makeBody() -> TaskGenerateBody {
        let place = store.locationService.place
        let outdoor = ["balcony", "terrace", "garden", "yard", "outdoor"]
        let names = Array(Set(store.plants.map(\.room)))
        let spaces = names.map { name in
            let saved = today?.spaces.first(where: { $0.name == name })
            return TaskSpaceBody(
                id: saved?.id,
                name: name,
                lightLevel: saved?.lightLevel,
                hasDirectSun: saved?.hasDirectSun ?? false,
                isOutdoor: outdoor.contains { name.lowercased().contains($0) },
                latitude: place?.latitude,
                longitude: place?.longitude
            )
        }
        let plants = store.plants.map { plant in
            TaskPlantBody(
                id: plant.id.uuidString,
                name: plant.displayTitle,
                scientificName: plant.scientificName,
                spaceName: plant.room,
                potSize: "medium",
                potMaterial: "plastic",
                plantSize: "medium",
                lastWateredAt: plant.lastWateredKnown ? plant.lastWatered : nil,
                lastWateredKnown: plant.lastWateredKnown
            )
        }
        return TaskGenerateBody(
            userId: CareUser.id,
            plants: plants,
            spaces: spaces,
            latitude: place?.latitude,
            longitude: place?.longitude,
            timezone: place?.timeZoneIdentifier,
            openedApp: true
        )
    }
}

extension HomeViewModel {
    fileprivate func apply(_ snapshot: TodayTasks) {
        today = snapshot
        Self.saveCache(snapshot)
        store.profile.dayStreak = snapshot.currentStreak
        promptLightIfNeeded(snapshot)
        notifyNewTasks(snapshot)
        store.persistAll()
    }

    fileprivate func applyLoadError(_ error: Error, keepCache: Bool) {
        if AppErrorMapper.isCancellation(error) {
            return
        }
        lastRefresh = Date()
        if keepCache && today != nil {
            state = .ready
            return
        }
        let mapped = AppErrorMapper.map(error, isOnline: store.networkMonitor.isOnline) ?? .unknown
        if mapped == .offline {
            state = .offline
        } else {
            state = .failed(mapped.userMessage)
        }
    }

    fileprivate static func loadCache() -> TodayTasks? {
        guard let data = UserDefaults.standard.data(forKey: SproutConfig.todayCacheKey) else {
            return nil
        }
        return try? JSONDecoder().decode(TodayTasks.self, from: data)
    }

    fileprivate static func saveCache(_ snapshot: TodayTasks) {
        if let data = try? JSONEncoder().encode(snapshot) {
            UserDefaults.standard.set(data, forKey: SproutConfig.todayCacheKey)
        }
    }
}
