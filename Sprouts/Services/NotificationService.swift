import Foundation
import UserNotifications

struct ReminderPreferences: Hashable {
    var isEnabled: Bool
    var hour: Int
    var minute: Int
    var eveningHour: Int
    var eveningMinute: Int
    var wateringOn: Bool
    var fertilizingOn: Bool
    var generalCareOn: Bool
    var recoveryCheckInsOn: Bool
    var weatherAlertsOn: Bool
}

@Observable
final class NotificationService {
    var authorizationGranted = false

    func requestAuthorization() async {
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
            authorizationGranted = granted
        } catch {
            authorizationGranted = false
        }
    }

    func apply(_ preferences: ReminderPreferences) async {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [
            "sprout.watering",
            "sprout.fertilizing",
            "sprout.general"
        ])
        guard preferences.isEnabled else { return }
        if preferences.wateringOn {
            await schedule(
                id: "sprout.watering",
                title: "Watering reminder",
                body: "Check soil moisture and water the plants that are thirsty.",
                hour: preferences.hour,
                minute: preferences.minute
            )
        }
        if preferences.fertilizingOn {
            await schedule(
                id: "sprout.fertilizing",
                title: "Fertilising reminder",
                body: "A light organic feed keeps roots strong this week.",
                hour: preferences.hour,
                minute: preferences.minute
            )
        }
        if preferences.generalCareOn {
            await schedule(
                id: "sprout.general",
                title: "General plant care",
                body: "Wipe leaves, rotate pots and peek at drainage.",
                hour: preferences.hour,
                minute: preferences.minute
            )
        }
    }

    func scheduleTask(id: String, title: String, body: String, hour: Int, minute: Int) async {
        await requestAuthorization()
        await schedule(id: "sprout.task.\(id)", title: title, body: body, hour: hour, minute: minute)
    }

    private func schedule(id: String, title: String, body: String, hour: Int, minute: Int) async {
        var date = DateComponents()
        date.hour = hour
        date.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: date, repeats: true)
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        do {
            try await UNUserNotificationCenter.current().add(request)
        } catch {
            return
        }
    }
}
