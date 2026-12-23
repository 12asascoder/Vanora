import WidgetKit

extension AppModel {
    /// Hands today's reminders to the widget, and refreshes it when they changed.
    func publishWidget() {
        let reminders = todaysTasks.map {
            WidgetReminder(
                id: $0.id, title: $0.title, subtitle: $0.subtitle, symbol: $0.symbol, isDone: isDone($0)
            )
        }
        let previous = WidgetSnapshot.load()
        guard previous?.reminders != reminders || previous?.isCurrent != true else {
            return
        }
        WidgetSnapshot(name: profile.displayName, reminders: reminders, updated: .now).save()
        WidgetCenter.shared.reloadTimelines(ofKind: WidgetShared.kind)
    }
}
