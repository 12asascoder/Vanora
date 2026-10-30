import Foundation

enum RecoveryCopy {
    static func substeps(for task: RecoveryTask) -> [RecoverySubstep] {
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

    static func dayCompleteTitle(day: Int) -> String {
        "Day \(day) complete"
    }

    static func dayCompleteDetail(plant: String, day: Int, total: Int) -> String {
        let name = plant.isEmpty ? "Your plant" : plant
        let unit = day == 1 ? "day" : "days"
        return "\(name) is \(day) \(unit) into a \(total)-day recovery."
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
