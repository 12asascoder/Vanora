import Foundation

/// What the app hands to the widget. This file is compiled into both the app and the widget.
nonisolated enum WidgetShared {
    static let appGroup = "group.scrouts.scrouts"
    static let key = "plantpot.widget.snapshot"
    static let kind = "PlantPotReminders"
}

/// One care reminder for today, such as "Water Money plant".
nonisolated struct WidgetReminder: Codable, Hashable, Identifiable, Sendable {
    let id: String
    let title: String
    let subtitle: String
    let symbol: String
    let isDone: Bool
    /// The real plant the task is about, such as "Aloe vera". Nil for tasks like fertiliser.
    var plant: String?
}

/// Today's reminders, written by the app and read by the widget through the app group.
nonisolated struct WidgetSnapshot: Codable, Hashable, Sendable {
    var name: String
    var reminders: [WidgetReminder]
    var updated: Date

    var pending: [WidgetReminder] { reminders.filter { !$0.isDone } }

    /// False once the day has rolled over and the app has not refreshed the list yet.
    var isCurrent: Bool { Calendar.current.isDateInToday(updated) }

    static func load() -> WidgetSnapshot? {
        guard let data = UserDefaults(suiteName: WidgetShared.appGroup)?.data(forKey: WidgetShared.key) else {
            return nil
        }
        return try? JSONDecoder().decode(WidgetSnapshot.self, from: data)
    }

    func save() {
        guard let data = try? JSONEncoder().encode(self) else {
            return
        }
        UserDefaults(suiteName: WidgetShared.appGroup)?.set(data, forKey: WidgetShared.key)
    }
}
