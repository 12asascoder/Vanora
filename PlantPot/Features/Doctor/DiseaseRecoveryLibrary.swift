import Foundation

/// Day-by-day next steps for a diagnosed disease, from `DiseaseGuide` (on-device).
enum DiseaseRecoveryLibrary {
    /// Unknown issues get general leaf-care steps.
    private static let general: [DiseaseGuide.Step] = [
        (1, "Remove badly damaged leaves", "Cut away leaves that are mostly dead or spotted. Bag and bin them."),
        (2, "Water the soil, not the leaves", "Water at the base in the morning so leaves stay dry."),
        (3, "Improve air flow", "Give the plant space from its neighbours."),
        (5, "Photo check-in", "Photograph the same leaves in similar light and compare."),
        (7, "Scan again", "Take a close photo of one affected leaf for a clearer diagnosis.")
    ].map { DiseaseGuide.Step(day: $0.0, title: $0.1, detail: $0.2) }

    static func plan(forDiseaseName raw: String) -> (name: String, protocolDays: Int, steps: [DiseaseGuide.Step]) {
        let key = DiseaseGuide.normalized(raw)
        let guide = key.isEmpty ? DiseaseGuide.match("Healthy") : DiseaseGuide.match(raw)
        guard let guide else {
            return ("Leaf issue", general.last?.day ?? 7, general)
        }
        return (guide.name, guide.protocolDays, guide.steps)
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
