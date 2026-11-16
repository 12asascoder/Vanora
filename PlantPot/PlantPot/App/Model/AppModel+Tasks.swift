import Foundation

// MARK: - Today's tasks and the care streak

extension AppModel {
    static func dayKey(_ date: Date = .now) -> String {
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    /// Today's tasks: what's due, plus anything already ticked off today.
    var todaysTasks: [CareTask] {
        let today = Self.dayKey()
        var done = completedTasks.filter { $0.day == today }.map(\.task)
        var doneIDs = Set(done.map(\.id))

        for plant in plants where plant.wasWateredToday() && !plant.isInClinic {
            let taskID = "water-\(plant.id)"
            if !doneIDs.contains(taskID) {
                let task = CareTask(
                    id: taskID,
                    kind: .water(plantID: plant.id),
                    title: "Water \(plant.name)",
                    subtitle: "\(plant.spot) · due every day",
                    artName: plant.artName,
                    symbol: "drop"
                )
                done.append(task)
                doneIDs.insert(taskID)
            }
        }

        let pending = dueTasks().filter { !doneIDs.contains($0.id) }
        return (pending + done).sorted { rank($0) < rank($1) }
    }

    func isDone(_ task: CareTask) -> Bool {
        let today = Self.dayKey()
        if completedTasks.contains(where: { $0.day == today && $0.task.id == task.id }) {
            return true
        }
        if case .water(let plantID) = task.kind,
           let plant = plants.first(where: { $0.id == plantID }),
           plant.wasWateredToday() {
            return true
        }
        return false
    }

    var doneCount: Int {
        todaysTasks.filter(isDone).count
    }

    /// Ticks a task off, or un-ticks it.
    func toggle(_ task: CareTask) {
        let today = Self.dayKey()
        let existing = completedTasks.firstIndex { $0.day == today && $0.task.id == task.id }
        if let index = existing {
            let entry = completedTasks.remove(at: index)
            undo(entry)
        } else {
            completedTasks.append(CompletedTask(day: today, task: task, previousWatering: apply(task)))
        }
        updateStreak()
        save()
    }

    /// Called right after a plant is added: records whether it was already watered today.
    /// Updates `lastWatered`, today's water task, and the care streak.
    func confirmAddedPlantWatering(plantID: String, wateredToday: Bool) {
        guard let index = garden.plants.firstIndex(where: { $0.id == plantID }) else {
            return
        }
        let plant = garden.plants[index]
        garden.plants[index].waterEveryDays = 1
        let today = Self.dayKey()
        let taskID = "water-\(plantID)"

        if wateredToday {
            let previous = garden.plants[index].lastWatered
            garden.plants[index].lastWatered = .now
            if garden.plants[index].health == .needsCare {
                garden.plants[index].health = .thriving
            }
            let task = CareTask(
                id: taskID,
                kind: .water(plantID: plantID),
                title: "Water \(plant.name)",
                subtitle: "\(plant.spot) · due every day",
                artName: plant.artName,
                symbol: "drop"
            )
            if !completedTasks.contains(where: { $0.day == today && $0.task.id == taskID }) {
                completedTasks.append(CompletedTask(day: today, task: task, previousWatering: previous))
            }
        } else {
            let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: .now) ?? .now
            garden.plants[index].lastWatered = yesterday
            completedTasks.removeAll { $0.day == today && $0.task.id == taskID }
        }

        updateStreak()
        save()
        rescheduleReminders()
    }

    // MARK: - Streak

    /// Days in a row with every task done, counting today once it's finished.
    var streak: Int {
        var count = 0
        var day = Date.now
        if !streakDays.contains(Self.dayKey(day)) {
            day = Calendar.current.date(byAdding: .day, value: -1, to: day) ?? day
        }
        while streakDays.contains(Self.dayKey(day)) {
            count += 1
            day = Calendar.current.date(byAdding: .day, value: -1, to: day) ?? day
        }
        return count
    }

    /// Monday-to-Sunday marks for the streak card.
    var weekMarks: [StreakDay] {
        var calendar = Calendar.current
        calendar.firstWeekday = 2
        let start = calendar.dateInterval(of: .weekOfYear, for: .now)?.start ?? .now
        let letters = ["M", "T", "W", "T", "F", "S", "S"]
        return (0..<7).map { offset in
            let date = calendar.date(byAdding: .day, value: offset, to: start) ?? start
            return StreakDay(
                letter: letters[offset],
                isDone: streakDays.contains(Self.dayKey(date)),
                isToday: calendar.isDateInToday(date)
            )
        }
    }

    // MARK: - Building tasks

    private func dueTasks() -> [CareTask] {
        var tasks: [CareTask] = []
        let exposed = plants.filter(\.isOutdoors)
        if reminders.weatherAlerts, weather?.stormTonight == true, !exposed.isEmpty {
            let names = exposed.prefix(2).map(\.name).joined(separator: " & ")
            tasks.append(CareTask(
                id: "storm", kind: .storm(plantIDs: exposed.map(\.id)), title: "Move \(names) inside",
                subtitle: "Rainstorm tonight from 9 pm", artName: nil, symbol: "cloud.bolt.rain"
            ))
        }
        for plant in plants where plant.isInClinic && reminders.recovery {
            tasks.append(CareTask(
                id: "checkin-\(plant.id)", kind: .checkIn(plantID: plant.id), title: "Check-in · \(plant.name)",
                subtitle: plant.careSummary, artName: plant.artName, symbol: "heart.text.square"
            ))
        }
        for plant in plants where !plant.isInClinic && reminders.watering && plant.daysUntilWatering() <= 0 {
            tasks.append(CareTask(
                id: "water-\(plant.id)", kind: .water(plantID: plant.id), title: "Water \(plant.name)",
                subtitle: "\(plant.spot) · due every day", artName: plant.artName, symbol: "drop"
            ))
        }
        if reminders.feeding {
            tasks += fertiliserTasks()
        }
        return tasks
    }

    private func fertiliserTasks() -> [CareTask] {
        let today = Self.dayKey()
        let doneBatchIDs = Set(completedTasks.filter { $0.day == today }.compactMap { entry -> FertiliserBatch.ID? in
            if case .fertiliser(let batchID) = entry.task.kind {
                return batchID
            }
            return nil
        })

        return fertiliser.activeBatches.compactMap { batch in
            guard !doneBatchIDs.contains(batch.id) else {
                return nil
            }
            guard let recipe = fertiliser.recipe(batch.recipeID), batch.currentStep < recipe.steps.count else {
                return nil
            }
            let step = recipe.steps[batch.currentStep]
            guard step.wait == nil || fertiliser.isDue(batch) else {
                return nil
            }
            return CareTask(
                id: "batch-\(batch.id.uuidString)-\(batch.currentStep)", kind: .fertiliser(batchID: batch.id),
                title: step.title, subtitle: "Compost corner · \(recipe.name)", artName: nil,
                symbol: "leaf.arrow.triangle.circlepath"
            )
        }
    }

    private func rank(_ task: CareTask) -> Int {
        switch task.kind {
        case .storm:
            return 0
        case .water:
            return 1
        case .checkIn:
            return 2
        case .fertiliser:
            return 3
        }
    }

    /// Carries out what a ticked task means. Returns the previous watering date for undo.
    private func apply(_ task: CareTask) -> Date? {
        switch task.kind {
        case .water(let plantID):
            guard let index = garden.plants.firstIndex(where: { $0.id == plantID }) else {
                return nil
            }
            let previous = garden.plants[index].lastWatered
            garden.plants[index].waterEveryDays = 1
            garden.plants[index].lastWatered = .now
            if garden.plants[index].health == .needsCare {
                garden.plants[index].health = .thriving
            }
            return previous
        case .fertiliser(let batchID):
            fertiliser.completeCurrentStep(of: batchID)
            return nil
        case .checkIn(let plantID):
            if let index = garden.plants.firstIndex(where: { $0.id == plantID }),
               let day = garden.plants[index].clinicDay {
                garden.plants[index].health = .recovering
                garden.plants[index].clinicDay = day
            }
            return nil
        case .storm:
            return nil
        }
    }

    private func undo(_ entry: CompletedTask) {
        switch entry.task.kind {
        case .water(let plantID):
            guard let index = garden.plants.firstIndex(where: { $0.id == plantID }) else {
                return
            }
            let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: .now) ?? .now
            garden.plants[index].lastWatered = entry.previousWatering ?? yesterday
        case .fertiliser(let batchID):
            fertiliser.undoCurrentStep(of: batchID)
        case .checkIn, .storm:
            break
        }
    }

    private func updateStreak() {
        let tasks = todaysTasks
        let today = Self.dayKey()
        if !tasks.isEmpty && tasks.allSatisfy(isDone) {
            streakDays.insert(today)
        } else {
            streakDays.remove(today)
        }
    }
}

/// One day on the streak card.
struct StreakDay: Hashable {
    let letter: String
    let isDone: Bool
    let isToday: Bool
}
