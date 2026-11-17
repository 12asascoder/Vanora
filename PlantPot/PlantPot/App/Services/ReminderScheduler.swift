import Foundation
import UserNotifications

/// Schedules the one gentle daily reminder.
enum ReminderScheduler {
    private static let dailyID = "plantpot.daily-reminder"

    /// Asks for permission the first time. Returns whether reminders can be shown.
    static func requestPermission() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .denied:
            return false
        default:
            return (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
        }
    }

    /// Replaces the daily reminder with one matching the current settings.
    static func update(settings: ReminderSettings, plantCount: Int) async {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [dailyID])
        guard settings.dailyEnabled, plantCount > 0, await requestPermission() else {
            return
        }
        let content = UNMutableNotificationContent()
        content.title = "Your garden"
        if settings.watering {
            content.body = plantCount == 1
                ? "Water your plant today."
                : "Water your \(plantCount) plants today."
        } else {
            content.body = plantCount == 1
                ? "See what your plant needs today."
                : "See what your \(plantCount) plants need today."
        }
        content.sound = .default
        var time = DateComponents()
        time.hour = settings.hour
        time.minute = settings.minute ?? 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: time, repeats: true)
        let request = UNNotificationRequest(identifier: dailyID, content: content, trigger: trigger)
        try? await center.add(request)
    }
}
