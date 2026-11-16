import Foundation

// MARK: - Bundled JSON (v2 concise)

struct DiseaseRecoveryFile: Codable, Sendable {
    var version: Int
    var entries: [DiseaseRecoveryEntry]
    var plans: [DiseaseRecoveryPlanCompact]
    var healthy: DiseaseRecoveryPlanCompact
    var fallback: DiseaseRecoveryPlanCompact
    var healthyEntries: [DiseaseRecoveryEntry]?

    enum CodingKeys: String, CodingKey {
        case version = "v"
        case entries
        case plans
        case healthy
        case fallback
        case healthyEntries
    }
}

struct DiseaseRecoveryEntry: Codable, Sendable {
    var id: String
    var disease: String
    var day: Int
    var title: String
    var detail: String
    var sourceName: String
    var sourceURL: String

    enum CodingKeys: String, CodingKey {
        case id
        case disease = "d"
        case day
        case title = "t"
        case detail = "x"
        case sourceName = "src"
        case sourceURL = "url"
    }
}

struct DiseaseRecoveryPlanCompact: Codable, Sendable {
    var id: String
    var name: String
    var aliases: [String]?
    var protocolDays: Int
    var summary: [DiseaseRecoveryStepCompact]?
    var entryIds: [String]?

    enum CodingKeys: String, CodingKey {
        case id
        case name = "n"
        case aliases = "aka"
        case protocolDays = "days"
        case summary = "sum"
        case entryIds
    }
}

struct DiseaseRecoveryStepCompact: Codable, Sendable {
    var title: String
    var detail: String
    var sourceName: String
    var sourceURL: String

    enum CodingKeys: String, CodingKey {
        case title = "t"
        case detail = "x"
        case sourceName = "src"
        case sourceURL = "url"
    }
}

/// Resolved plan used by UI (keeps older call sites simple).
struct DiseaseRecoveryPlan: Sendable {
    var id: String
    var name: String
    var aliases: [String]
    var protocolDays: Int
    var summarySteps: [DiseaseRecoveryStepCompact]
    var days: [DiseaseRecoveryEntry]
}

// MARK: - Library

/// On-device disease → day-by-day recovery solutions (no backend required).
enum DiseaseRecoveryLibrary {
    private static let file: DiseaseRecoveryFile = {
        if let url = Bundle.main.url(forResource: "disease_recovery_solutions", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode(DiseaseRecoveryFile.self, from: data) {
            return decoded
        }
        return DiseaseRecoveryFile(
            version: 0,
            entries: [],
            plans: [],
            healthy: .emptyHealthy,
            fallback: .emptyFallback,
            healthyEntries: nil
        )
    }()

    private static let entriesByDisease: [String: [DiseaseRecoveryEntry]] = {
        var map: [String: [DiseaseRecoveryEntry]] = [:]
        for entry in file.entries {
            let key = normalized(entry.disease)
            map[key, default: []].append(entry)
        }
        for key in map.keys {
            map[key]?.sort { $0.day < $1.day }
        }
        return map
    }()

    static var entryCount: Int { file.entries.count }

    static func plan(forDiseaseName raw: String) -> DiseaseRecoveryPlan {
        let key = normalized(raw)
        if key.isEmpty || key == "healthy" || key.hasSuffix(" healthy") {
            return resolved(
                plan: file.healthy,
                fallbackName: "Healthy",
                entries: file.healthyEntries ?? []
            )
        }
        if let exact = file.plans.first(where: { $0.id == key || normalized($0.name) == key }) {
            return resolved(plan: exact, fallbackName: exact.name, entries: dayEntries(for: exact.name))
        }
        for plan in file.plans {
            let aliases = ([plan.id, normalized(plan.name)] + (plan.aliases ?? [])).map {
                normalized($0)
            }
            if aliases.contains(where: { !$0.isEmpty && (key.contains($0) || $0.contains(key)) }) {
                return resolved(plan: plan, fallbackName: plan.name, entries: dayEntries(for: plan.name))
            }
        }
        if let matchedEntries = bestEntryGroup(for: key), matchedEntries.isEmpty == false {
            let name = matchedEntries[0].disease
            return DiseaseRecoveryPlan(
                id: normalized(name),
                name: name,
                aliases: [normalized(name)],
                protocolDays: matchedEntries.map(\.day).max() ?? matchedEntries.count,
                summarySteps: Array(matchedEntries.prefix(4)).map {
                    DiseaseRecoveryStepCompact(
                        title: $0.title,
                        detail: $0.detail,
                        sourceName: $0.sourceName,
                        sourceURL: $0.sourceURL
                    )
                },
                days: matchedEntries
            )
        }
        return resolved(plan: file.fallback, fallbackName: "Leaf issue", entries: [])
    }

    /// Short sourced steps for the diagnosis report card.
    static func careSteps(forDiseaseName raw: String) -> [CareStep] {
        let plan = plan(forDiseaseName: raw)
        return plan.summarySteps.enumerated().map { index, step in
            CareStep(
                id: UUID(),
                order: index + 1,
                title: step.title,
                detail: step.detail,
                sourceName: step.sourceName,
                sourceURL: step.sourceURL
            )
        }
    }

    /// One task per protocol day — never clones the full set onto every day.
    static func recoveryTasks(forDiseaseName raw: String) -> (days: Int, tasks: [RecoveryTask]) {
        let plan = plan(forDiseaseName: raw)
        let days = max(plan.protocolDays, plan.days.count, 1)
        let tasks: [RecoveryTask] = plan.days.map { dayTask in
            RecoveryTask(
                id: UUID(),
                title: dayTask.title,
                detail: dayTask.detail,
                isDone: false,
                sourceName: dayTask.sourceName.isEmpty
                    ? "Plant Pot recovery protocol"
                    : dayTask.sourceName,
                day: dayTask.day,
                when: dayTask.day == 1 ? "Today" : "Day \(dayTask.day)"
            )
        }
        if tasks.isEmpty {
            return (days, fallbackTasks(days: days))
        }
        return (days, tasks)
    }

    static func normalized(_ text: String) -> String {
        text.lowercased()
            .replacingOccurrences(of: "_", with: " ")
            .replacingOccurrences(of: "(", with: " ")
            .replacingOccurrences(of: ")", with: " ")
            .replacingOccurrences(of: ",", with: " ")
            .split(whereSeparator: \.isWhitespace)
            .joined(separator: " ")
    }

    private static func dayEntries(for diseaseName: String) -> [DiseaseRecoveryEntry] {
        let key = normalized(diseaseName)
        if let exact = entriesByDisease[key] {
            return exact
        }
        return bestEntryGroup(for: key) ?? []
    }

    private static func bestEntryGroup(for key: String) -> [DiseaseRecoveryEntry]? {
        let hit = entriesByDisease.keys
            .filter { !$0.isEmpty && (key.contains($0) || $0.contains(key)) }
            .sorted { $0.count > $1.count }
            .first
        return hit.flatMap { entriesByDisease[$0] }
    }

    private static func resolved(
        plan: DiseaseRecoveryPlanCompact,
        fallbackName: String,
        entries: [DiseaseRecoveryEntry]
    ) -> DiseaseRecoveryPlan {
        var days = entries
        if days.isEmpty, let ids = plan.entryIds, ids.isEmpty == false {
            let wanted = Set(ids)
            days = file.entries.filter { wanted.contains($0.id) }.sorted { $0.day < $1.day }
        }
        if days.isEmpty {
            days = dayEntries(for: plan.name)
        }
        return DiseaseRecoveryPlan(
            id: plan.id,
            name: plan.name.isEmpty ? fallbackName : plan.name,
            aliases: plan.aliases ?? [],
            protocolDays: max(plan.protocolDays, days.count, 1),
            summarySteps: plan.summary ?? [],
            days: days
        )
    }

    private static func fallbackTasks(days: Int) -> [RecoveryTask] {
        let titles = [
            "Remove badly damaged tissue",
            "Improve air flow around the plant",
            "Water the soil, not the leaves",
            "Clean tools after you finish",
            "Photo check-in",
            "Scout for spread",
            "Steady ongoing care"
        ]
        let details = [
            "Cut away leaves that are mostly dead or heavily spotted. Bag and bin them.",
            "Thin crowded stems so leaves dry faster after dew or watering.",
            "Water at the base in the morning. Keep foliage dry while spots are active.",
            "Wipe blades with alcohol or soapy water before moving to a healthy plant.",
            "Photograph the same leaf cluster in similar light and compare with yesterday.",
            "Check nearby plants for the same symptoms and isolate early if needed.",
            "Keep light and feeding stable while the plant recovers."
        ]
        return (1...days).map { day in
            let index = (day - 1) % titles.count
            return RecoveryTask(
                id: UUID(),
                title: titles[index],
                detail: details[index],
                isDone: false,
                sourceName: "Plant Pot recovery protocol",
                day: day,
                when: day == 1 ? "Today" : "Day \(day)"
            )
        }
    }
}

private extension DiseaseRecoveryPlanCompact {
    static var emptyFallback: DiseaseRecoveryPlanCompact {
        DiseaseRecoveryPlanCompact(
            id: "generic",
            name: "Leaf issue",
            aliases: nil,
            protocolDays: 7,
            summary: nil,
            entryIds: nil
        )
    }

    static var emptyHealthy: DiseaseRecoveryPlanCompact {
        DiseaseRecoveryPlanCompact(
            id: "healthy",
            name: "Healthy",
            aliases: nil,
            protocolDays: 3,
            summary: [
                DiseaseRecoveryStepCompact(
                    title: "Keep the usual care",
                    detail: "Water when the top soil is dry and keep the plant in its usual light.",
                    sourceName: "Plant Pot recovery protocol",
                    sourceURL: ""
                )
            ],
            entryIds: nil
        )
    }
}
