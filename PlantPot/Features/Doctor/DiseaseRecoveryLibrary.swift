import Foundation

/// Day-by-day next steps for a diagnosed disease, from `DiseaseGuide` (on-device).
enum DiseaseRecoveryLibrary {
    /// Unknown issues get general leaf-care steps.
    private static let general: [DiseaseGuide.Step] = [
        DiseaseGuide.Step(1, "Remove badly damaged leaves",
            "Cut away leaves that are mostly dead or spotted. Bag and bin them."),
        DiseaseGuide.Step(2, "Water the soil, not the leaves", "Water at the base in the morning so leaves stay dry."),
        DiseaseGuide.Step(3, "Improve air flow", "Give the plant space from its neighbours."),
        DiseaseGuide.Step(5, "Photo check-in", "Photograph the same leaves in similar light and compare."),
        DiseaseGuide.Step(7, "Scan again", "Take a close photo of one affected leaf for a clearer diagnosis.")
    ]

    struct Plan {
        let name: String
        let protocolDays: Int
        let steps: [DiseaseGuide.Step]
    }

    static func plan(forDiseaseName raw: String) -> Plan {
        let key = DiseaseGuide.normalized(raw)
        let guide = key.isEmpty ? DiseaseGuide.match("Healthy") : DiseaseGuide.match(raw)
        guard let guide else {
            return Plan(name: "Leaf issue", protocolDays: general.last?.day ?? 7, steps: general)
        }
        return Plan(name: guide.name, protocolDays: guide.protocolDays, steps: guide.steps)
    }

    /// The first next steps, for the diagnosis report card.
    static func careSteps(forDiseaseName raw: String) -> [CareStep] {
        plan(forDiseaseName: raw).steps.prefix(4).enumerated().map { index, step in
            CareStep(id: UUID(), order: index + 1, title: step.title, detail: step.detail,
                     sourceName: DiseaseGuide.source, sourceURL: "")
        }
    }

    /// One task per step, on the day it is due.
    static func recoveryTasks(forDiseaseName raw: String) -> (days: Int, tasks: [RecoveryTask]) {
        let plan = plan(forDiseaseName: raw)
        let tasks = plan.steps.map { step in
            RecoveryTask(id: UUID(), title: step.title, detail: step.detail, isDone: false,
                         sourceName: DiseaseGuide.source, day: step.day,
                         when: step.day == 1 ? "Today" : "Day \(step.day)")
        }
        return (plan.protocolDays, tasks)
    }
}
