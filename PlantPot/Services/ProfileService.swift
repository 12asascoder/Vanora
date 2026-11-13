import Foundation

struct ProfileSnapshot: Hashable {
    var name: String
    var email: String
    var dayStreak: Int
    var badgeCount: Int
    var latestWin: String
    var latestWinDetail: String
    var locationName: String
}

protocol ProfileServing: AnyObject {
    func snapshot() -> ProfileSnapshot
}

final class MockProfileService: ProfileServing {
    func snapshot() -> ProfileSnapshot {
        ProfileSnapshot(
            name: "Rajni",
            email: "rajni@example.com",
            dayStreak: 4,
            badgeCount: 78,
            latestWin: "Week of care",
            latestWinDetail: "4 days of showing up for your buddies.",
            locationName: "Chennai, IN"
        )
    }
}
