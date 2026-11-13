import Foundation

enum LocalRecoveryBuilder {
    static func track(from diagnosis: Diagnosis) -> RecoveryTrack {
        prepared(rawTrack(plant: diagnosis.plantName, issue: diagnosis.diseaseName, steps: diagnosis.steps))
    }

    static func track(from summary: DiagnosisSummary) -> RecoveryTrack {
        if let diagnosis = summary.diagnosis, diagnosis.isUnsure == false {
            return track(from: diagnosis)
        }
        return prepared(
            rawTrack(plant: summary.plantName, issue: summary.issue, steps: [])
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
        let unique = uniqueSteps(incoming.tasks)
        let source = unique.isEmpty ? incoming.tasks : unique
        let days = max(incoming.totalDays, 1)
        var tasks: [RecoveryTask] = []
        for day in 1...days {
            for step in source {
                tasks.append(
                    RecoveryTask(
                        id: UUID(),
                        title: step.title,
                        detail: step.detail,
                        isDone: false,
                        sourceName: step.sourceName,
                        day: day,
                        when: day == 1 ? "Today" : "Day \(day)"
                    )
                )
            }
        }
        if tasks.isEmpty {
            tasks = fallbackTasks(days: days)
        }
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

    private static func rawTrack(plant: String, issue: String, steps: [CareStep]) -> RecoveryTrack {
        let sourced = steps.filter { $0.sourceName.isEmpty == false }
        let used = sourced.isEmpty ? steps : sourced
        let days = max(5, used.isEmpty ? 5 : min(used.count, 7))
        let tasks = used.map { step in
            RecoveryTask(
                id: UUID(),
                title: step.title,
                detail: step.detail,
                isDone: false,
                sourceName: step.sourceName,
                day: 1,
                when: "Today"
            )
        }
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

    private static func fallbackTasks(days: Int) -> [RecoveryTask] {
        (1...days).map { day in
            RecoveryTask(
                id: UUID(),
                title: "Scout and continue ongoing care",
                detail: "Check new growth. Keep airflow. Note whether symptoms are slowing.",
                isDone: false,
                sourceName: "\(PlantPotConstants.appName) recovery protocol",
                day: day,
                when: day == 1 ? "Today" : "Day \(day)"
            )
        }
    }
}
