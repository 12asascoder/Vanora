import WidgetKit

extension AppModel {
    /// Hands today's reminders to the widget, and refreshes it when they changed.
    func publishWidget() {
        let reminders = todaysTasks.map {
            WidgetReminder(
                id: $0.id, title: $0.title, subtitle: $0.subtitle, symbol: $0.symbol, isDone: isDone($0),
                plant: plantName(for: $0)
            )
        }
        if let previous = WidgetSnapshot.load(), previous.isCurrent, previous.reminders == reminders {
            return
        }
        WidgetSnapshot(name: profile.displayName, reminders: reminders, updated: .now).save()
        WidgetCenter.shared.reloadTimelines(ofKind: WidgetShared.kind)
    }

    /// The real name of the plant (or plants) a task is about.
    private func plantName(for task: CareTask) -> String? {
        switch task.kind {
        case .water(let plantID), .checkIn(let plantID):
            return plants.first { $0.id == plantID }?.name
        case .storm(let plantIDs):
            let names = plants.filter { plantIDs.contains($0.id) }.map(\.name)
            return names.isEmpty ? nil : names.prefix(2).joined(separator: " and ")
        case .fertiliser:
            return nil
        }
    }
}
