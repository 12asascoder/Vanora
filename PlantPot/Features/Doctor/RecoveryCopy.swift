import Foundation

struct RecoveryPlanPhase: Identifiable, Hashable {
    var id: Int
    var dayLabel: String
    var title: String
    var detail: String
    /// The phase the plant's current day falls in.
    var isCurrent = false
}

enum RecoveryCopy {
    static func substeps(for task: RecoveryTask) -> [RecoverySubstep] {
        if let guide = RecoveryStepGuide.guide(for: task.title) {
            return guide.dos.map { RecoverySubstep(id: UUID(), title: $0) }
        }
        let bits = task.detail
            .split(separator: ".")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.isEmpty == false && $0.count > 8 }
        if bits.count >= 2 {
            return Array(bits.prefix(3)).map { text in
                RecoverySubstep(id: UUID(), title: capitalize(text))
            }
        }
        return [
            RecoverySubstep(id: UUID(), title: "Start with the oldest infected tissue"),
            RecoverySubstep(id: UUID(), title: "Work carefully around healthy tissue"),
            RecoverySubstep(id: UUID(), title: "Clear debris away from the plant")
        ]
    }

    static func donts(for task: RecoveryTask) -> [String] {
        if let guide = RecoveryStepGuide.guide(for: task.title) {
            return guide.donts
        }
        let title = task.title.lowercased()
        if title.contains("water") {
            return [
                "Don’t soak the soil late in the evening",
                "Don’t wet the leaves when spots are active"
            ]
        }
        if title.contains("air") || title.contains("thin") || title.contains("space") {
            return [
                "Don’t crowd neighbouring plants tightly",
                "Don’t leave wet leaves overnight"
            ]
        }
        if title.contains("photo") || title.contains("check") {
            return [
                "Don’t change the angle every time",
                "Don’t shoot in harsh flash glare"
            ]
        }
        if title.contains("cut") || title.contains("remove") || title.contains("clean") {
            return [
                "Don’t compost diseased leaves",
                "Don’t reuse uncleaned tools on healthy plants"
            ]
        }
        return [
            "Don’t rush this step if the plant looks stressed",
            "Don’t apply treatments in harsh midday sun"
        ]
    }

    static func why(for task: RecoveryTask) -> String {
        let detail = task.detail.trimmingCharacters(in: .whitespacesAndNewlines)
        if detail.isEmpty == false {
            return detail
        }
        return "Steady daily care keeps infection from spreading while new growth recovers."
    }

    /// Which looping demo illustration to show for a recovery step.
    static func demoKind(for task: RecoveryTask) -> RecoveryDemoKind {
        let title = task.title.lowercased()
        if title.contains("photo") || title.contains("check-in") || title.contains("check in") {
            return .photo
        }
        if title.contains("wipe") || title.contains("dust") {
            return .wipe
        }
        if title.contains("water") || title.contains("mist") || title.contains("dry") {
            return .water
        }
        if title.contains("air") || title.contains("thin") || title.contains("space") || title.contains("stake") {
            return .airflow
        }
        if title.contains("cut") || title.contains("remove") || title.contains("clean") || title.contains("snip") {
            return .remove
        }
        return .inspect
    }

    static func recoveryEstimate(days: Int) -> String {
        "About \(max(days, 1)) days to recover"
    }

    static func planPhases(for track: RecoveryTrack) -> [RecoveryPlanPhase] {
        let total = max(track.totalDays, 1)
        let earlyEnd = max(1, total / 3)
        let midEnd = max(earlyEnd + 1, (total * 2) / 3)
        let titles = Array(
            Set(track.tasks.map(\.title).filter { $0.isEmpty == false })
        ).sorted()
        let first = titles.first ?? "Remove and clean"
        let second = titles.dropFirst().first ?? "Protect and dry"
        let third = titles.dropFirst(2).first ?? "Check new growth"
        let day = min(max(track.day, 1), total)
        let current = day <= earlyEnd ? 1 : (day <= midEnd ? 2 : 3)
        let phases = [
            RecoveryPlanPhase(
                id: 1,
                dayLabel: earlyEnd == 1 ? "Day 1" : "Days 1–\(earlyEnd)",
                title: first,
                detail: "Cut away infection, clean tools, open up airflow."
            ),
            RecoveryPlanPhase(
                id: 2,
                dayLabel: midEnd <= earlyEnd + 1
                    ? "Day \(min(earlyEnd + 1, total))"
                    : "Days \(earlyEnd + 1)–\(midEnd)",
                title: second,
                detail: "Morning watering only, photo check-ins every few days."
            ),
            RecoveryPlanPhase(
                id: 3,
                dayLabel: midEnd >= total
                    ? "Day \(total)"
                    : "Days \(midEnd + 1)–\(total)",
                title: third,
                detail: "Look for clean new leaves before calling it recovered."
            )
        ]
        return phases.map { phase in
            var marked = phase
            marked.isCurrent = phase.id == current
            if marked.isCurrent {
                marked.dayLabel += " · now"
            }
            return marked
        }
    }

    static func dayCompleteTitle(day: Int) -> String {
        "Day \(day) complete"
    }

    static func dayCompleteDetail(plant: String, day: Int, total: Int) -> String {
        let name = plant.isEmpty ? "Your plant" : plant
        if day >= total {
            return "\(name) has finished today’s care. Keep watching new growth."
        }
        return "\(name) is now resting in the plant clinic. Tomorrow: keep the next care steps going."
    }

    static func startCareTitle(done: Int, complete: Bool) -> String {
        if complete {
            return "Continue"
        }
        if done > 0 {
            return "Continue today's care"
        }
        return "Start today's care"
    }

    static func resultTitle(plant: String, condition: RecoveryCondition) -> String {
        let name = plant.isEmpty ? "Your plant" : plant
        switch condition {
        case .better: return "\(name) is getting better"
        case .same: return "\(name) looks the same"
        case .worse: return "\(name) is getting worse"
        }
    }

    static func resultMessage(_ condition: RecoveryCondition) -> String {
        switch condition {
        case .better:
            return "Recovery moved up a level. Keep going with today's steps."
        case .same:
            return "No change in level. Keep the daily steps going."
        case .worse:
            return "Symptoms look stronger. Re-diagnose for a fresh plan."
        }
    }

    private static func capitalize(_ text: String) -> String {
        guard let first = text.first else {
            return text
        }
        return first.uppercased() + text.dropFirst()
    }
}
