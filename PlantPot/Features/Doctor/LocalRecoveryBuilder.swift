import Foundation

enum LocalRecoveryBuilder {
    static func track(from diagnosis: Diagnosis) -> RecoveryTrack {
        prepared(
            libraryTrack(
                plant: diagnosis.plantName,
                issue: diagnosis.diseaseName,
                diagnosisSteps: diagnosis.steps
            )
        )
    }

    static func track(from summary: DiagnosisSummary) -> RecoveryTrack {
        if let diagnosis = summary.diagnosis, diagnosis.isUnsure == false {
            return track(from: diagnosis)
        }
        return prepared(
            libraryTrack(plant: summary.plantName, issue: summary.issue, diagnosisSteps: [])
        )
    }

    static func prepared(_ incoming: RecoveryTrack) -> RecoveryTrack {
        // Keep an in-progress / restored plan intact (including garden link).
        if incoming.day > 1 || incoming.doneCount > 0 || incoming.tasks.contains(where: { $0.day > 1 }) {
            var kept = incoming
            kept.plantName = CareGardenPlantMatcher.displayName(from: incoming.plantName)
            kept.totalDays = max(incoming.totalDays, 1)
            kept.unlockedDay = max(incoming.unlockedDay, incoming.day, 1)
            kept.totalTasks = max(incoming.totalTasks, incoming.tasks.count)
            return kept
        }

        // Prefer the bundled day-by-day library so each day is a distinct step.
        let library = DiseaseRecoveryLibrary.recoveryTasks(forDiseaseName: incoming.issue)
        let tasks: [RecoveryTask]
        if library.tasks.count >= library.days {
            tasks = library.tasks
        } else if incoming.tasks.isEmpty == false {
            tasks = scheduleUnique(steps: uniqueSteps(incoming.tasks), days: max(incoming.totalDays, 5))
        } else {
            tasks = library.tasks
        }

        let days = max(incoming.totalDays, library.days, tasks.map(\.day).max() ?? 1, 1)
        return RecoveryTrack(
            plantName: CareGardenPlantMatcher.displayName(from: incoming.plantName),
            day: 1,
            totalDays: days,
            doneCount: 0,
            totalTasks: tasks.count,
            tasks: tasks,
            photos: incoming.photos,
            issue: incoming.issue,
            experiencePoints: max(incoming.experiencePoints, 20),
            level: incoming.level,
            unlockedDay: 1,
            linkedPlantID: incoming.linkedPlantID
        )
    }

    /// Builds a fresh track from the on-device solutions JSON (plus optional diagnosis steps).
    private static func libraryTrack(
        plant: String,
        issue: String,
        diagnosisSteps: [CareStep]
    ) -> RecoveryTrack {
        let library = DiseaseRecoveryLibrary.recoveryTasks(forDiseaseName: issue)
        var tasks = library.tasks
        if tasks.isEmpty, diagnosisSteps.isEmpty == false {
            let sourced = diagnosisSteps.filter { $0.sourceName.isEmpty == false }
            let used = sourced.isEmpty ? diagnosisSteps : sourced
            let mapped = used.map {
                RecoveryTask(
                    id: UUID(),
                    title: $0.title,
                    detail: $0.detail,
                    isDone: false,
                    sourceName: $0.sourceName,
                    day: 1,
                    when: "Today"
                )
            }
            tasks = scheduleUnique(steps: uniqueSteps(mapped), days: max(5, min(used.count, 7)))
        }
        let days = max(library.days, tasks.map(\.day).max() ?? 5, 1)
        return RecoveryTrack(
            plantName: CareGardenPlantMatcher.displayName(from: plant),
            day: 1,
            totalDays: days,
            doneCount: 0,
            totalTasks: tasks.count,
            tasks: tasks,
            photos: [],
            issue: issue
        )
    }

    /// Spreads unique steps across days — never clones the whole list onto every day.
    private static func scheduleUnique(steps: [RecoveryTask], days: Int) -> [RecoveryTask] {
        guard steps.isEmpty == false else {
            return DiseaseRecoveryLibrary.recoveryTasks(forDiseaseName: "").tasks
        }
        return (1...days).map { day in
            let step = steps[(day - 1) % steps.count]
            let cycle = (day - 1) / steps.count
            var detail = step.detail
            if cycle > 0 {
                detail = "Continue: \(detail.trimmingCharacters(in: CharacterSet(charactersIn: "."))). "
                    + "Compare with day \(day - steps.count)."
            }
            return RecoveryTask(
                id: UUID(),
                title: step.title,
                detail: detail,
                isDone: false,
                sourceName: step.sourceName,
                day: day,
                when: day == 1 ? "Today" : "Day \(day)"
            )
        }
    }

    private static func uniqueSteps(_ tasks: [RecoveryTask]) -> [RecoveryTask] {
        var seen = Set<String>()
        var unique: [RecoveryTask] = []
        for task in tasks {
            let key = task.title.lowercased()
            if seen.contains(key) {
                continue
            }
            seen.insert(key)
            unique.append(task)
        }
        return unique
    }
}
