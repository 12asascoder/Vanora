import SwiftUI

#Preview("No plants") {
    HomeStack(store: HomePreviewStore.empty, router: AppRouter())
}

#Preview("Tasks pending") {
    HomeStack(store: HomePreviewStore.pending, router: AppRouter())
}

#Preview("All done") {
    HomeStack(store: HomePreviewStore.done, router: AppRouter())
}

#Preview("Error") {
    HomeStack(store: HomePreviewStore.failed, router: AppRouter())
}

enum HomePreviewStore {
    static var empty: AppStore {
        let store = AppStore(inMemory: true, taskService: PreviewTaskService(kind: .empty))
        store.plants = []
        return store
    }

    static var pending: AppStore {
        let store = AppStore(inMemory: true, taskService: PreviewTaskService(kind: .pending))
        return store
    }

    static var done: AppStore {
        AppStore(inMemory: true, taskService: PreviewTaskService(kind: .done))
    }

    static var failed: AppStore {
        AppStore(inMemory: true, taskService: PreviewTaskService(kind: .failed))
    }
}

final class PreviewTaskService: TaskServing {
    enum Kind {
        case empty
        case pending
        case done
        case failed
    }

    var kind: Kind

    init(kind: Kind) {
        self.kind = kind
    }

    func generate(body: TaskGenerateBody, token: String?) async throws -> TodayTasks {
        if kind == .failed {
            throw AppNetworkError.timeout
        }
        if kind == .empty || body.plants.isEmpty {
            return snapshot(tasks: 0, plants: [])
        }
        let cards = body.plants.enumerated().map { index, plant in
            card(for: plant, index: index)
        }
        let left = cards.filter { $0.topTask != nil }.count
        return snapshot(tasks: left, plants: cards)
    }

    func today(token: String?) async throws -> TodayTasks {
        try await generate(
            body: TaskGenerateBody(
                userId: CareUser.id,
                plants: [],
                spaces: [],
                latitude: nil,
                longitude: nil,
                timezone: nil,
                openedApp: true
            ),
            token: token
        )
    }

    private func card(for plant: TaskPlantBody, index: Int) -> CarePlantDay {
        if kind == .done {
            return CarePlantDay(
                plantId: plant.id,
                name: plant.name,
                spaceId: plant.spaceName,
                spaceName: plant.spaceName,
                topTask: nil,
                otherTasks: [],
                statusLine: "Next water in 5 days",
                buttonTitle: nil,
                buttonSymbol: nil,
                needsSoilCheck: false,
                needsLightInfo: false,
                nextWaterInDays: 5
            )
        }
        let isMove = index == 1
        return CarePlantDay(
            plantId: plant.id,
            name: plant.name,
            spaceId: plant.spaceName,
            spaceName: plant.spaceName,
            topTask: CareTask(
                id: isMove ? "move-\(plant.id)" : "water-\(plant.id)",
                plantId: plant.id,
                type: isMove ? "move" : "water",
                status: "pending",
                dueDate: "2026-10-29",
                reasonCode: isMove ? "low_light" : nil,
                reasonText: isMove ? "Low light alert" : nil,
                suggestedSpaceId: isMove ? "living" : nil,
                needsSoilCheck: isMove == false,
                snoozedUntil: nil
            ),
            otherTasks: [],
            statusLine: isMove ? "Low light alert" : "Needs water today",
            buttonTitle: isMove ? "Move" : "Water",
            buttonSymbol: isMove ? "paperplane.fill" : "drop.fill",
            needsSoilCheck: isMove == false,
            needsLightInfo: false,
            nextWaterInDays: isMove ? 12 : 0
        )
    }

    func complete(taskId: String, token: String?) async throws -> TodayTasks {
        kind = .done
        return try await today(token: token)
    }

    func snooze(taskId: String, days: Int, token: String?) async throws -> TodayTasks {
        try await today(token: token)
    }

    func movePlant(plantId: String, spaceId: String, token: String?) async throws -> TodayTasks {
        kind = .done
        return try await today(token: token)
    }

    func setLight(spaceId: String, light: String, sun: Bool, token: String?) async throws -> TodayTasks {
        try await today(token: token)
    }

    private func snapshot(tasks: Int, plants: [CarePlantDay]) -> TodayTasks {
        TodayTasks(
            tasksLeft: tasks,
            summaryText: tasks == 0
                ? "All done, your garden is happy"
                : "Money Plant is feeling thirsty, and your Snake Plant misses the gentle sun.",
            currentStreak: tasks == 0 ? 4 : 3,
            longestStreak: 4,
            week: tasks == 0
                ? [true, true, true, true, false, false, false]
                : [true, true, true, false, false, false, false],
            plants: plants,
            spaces: [
                CareSpace(
                    id: "living",
                    name: "Living room",
                    lightLevel: "bright_indirect",
                    hasDirectSun: false,
                    isOutdoor: false,
                    isSuggested: true
                ),
                CareSpace(
                    id: "bed",
                    name: "Bedroom",
                    lightLevel: "low",
                    hasDirectSun: false,
                    isOutdoor: false,
                    isSuggested: false
                )
            ]
        )
    }

}
