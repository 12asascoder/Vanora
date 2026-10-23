import Foundation

struct ProfileMenuItem: Identifiable, Hashable {
    var id: UUID
    var title: String
    var subtitle: String?
    var symbolName: String
    var route: GardenRoute?
}

struct UserProfileInfo: Hashable {
    var name: String
    var email: String
    var plantCount: Int
    var streakDays: Int
    var badgeCount: Int
    var latestWinTitle: String
    var latestWinSubtitle: String
    var reminderSummary: String
    var locationSummary: String
    var accountSummary: String
    var helpSummary: String
}

struct HomeGreeting: Hashable {
    var hello: String
    var name: String
    var weatherLine: String
    var streakDays: Int
    var tasksLeft: Int
    var careNote: String
}
