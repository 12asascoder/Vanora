import Foundation

enum GardenMockData {
    static let showsFilledWishlist = true

    static let greeting = HomeGreeting(
        hello: "Good morning,",
        name: "Rajni",
        weatherLine: "Chennai : 31°C • 68% Humidity • Partly Sunny",
        streakDays: 4,
        tasksLeft: 2,
        careNote: "Money Plant is feeling thirsty, and your Snake Plant misses the gentle sun."
    )

    static let profile = UserProfileInfo(
        name: "Rajni",
        email: "rajni@example.com",
        plantCount: 6,
        streakDays: 4,
        badgeCount: 78,
        latestWinTitle: "Your latest win: Week of care",
        latestWinSubtitle: "4 days of showing up for your buddies.",
        reminderSummary: "Daily at 9:00 AM",
        locationSummary: "Chennai, IND",
        accountSummary: "Manage backup and preferences",
        helpSummary: "We're here to help you grow"
    )

    static let menuItems: [ProfileMenuItem] = [
        ProfileMenuItem(
            id: GardenMockIDs.menuWishlist,
            title: "My Wishlist",
            subtitle: nil,
            symbolName: "bookmark",
            route: .wishlist
        ),
        ProfileMenuItem(
            id: GardenMockIDs.menuReminders,
            title: "Care reminders",
            subtitle: profile.reminderSummary,
            symbolName: "bell",
            route: .reminders
        ),
        ProfileMenuItem(
            id: GardenMockIDs.menuSettings,
            title: "Settings & Preferences",
            subtitle: nil,
            symbolName: "slider.horizontal.3",
            route: nil
        ),
        ProfileMenuItem(
            id: GardenMockIDs.menuLocation,
            title: "Location & spaces",
            subtitle: profile.locationSummary,
            symbolName: "mappin",
            route: nil
        ),
        ProfileMenuItem(
            id: GardenMockIDs.menuAccount,
            title: "Account & privacy",
            subtitle: profile.accountSummary,
            symbolName: "person.text.rectangle",
            route: nil
        ),
        ProfileMenuItem(
            id: GardenMockIDs.menuHelp,
            title: "Help & feedback",
            subtitle: profile.helpSummary,
            symbolName: "questionmark.bubble",
            route: nil
        )
    ]

    static let wishlistItems: [WishlistPlant] = [
        WishlistPlant(
            id: GardenMockIDs.wishMonstera,
            plantID: GardenMockIDs.monstera,
            name: "Monstera Deliciosa",
            category: "Indoor Plant",
            summary: GardenMockCopy.tropical,
            lightInfo: "Bright, indirect sunlight",
            imageName: "plant_monstera",
            symbolName: "leaf.fill",
            fallbackHue: 0.30
        ),
        WishlistPlant(
            id: GardenMockIDs.wishAloe,
            plantID: GardenMockIDs.aloe,
            name: "Aloe Vera",
            category: "Outdoor Plant",
            summary: GardenMockCopy.tropical,
            lightInfo: "Bright, indirect sunlight",
            imageName: "plant_aloe",
            symbolName: "leaf.fill",
            fallbackHue: 0.26
        )
    ]

    static let reminderKinds: [ReminderKind] = [
        ReminderKind(
            id: GardenMockIDs.reminderWater,
            title: "Watering",
            subtitle: "Soil moisture inspection",
            symbolName: "drop.fill",
            startsSelected: true
        ),
        ReminderKind(
            id: GardenMockIDs.reminderFeed,
            title: "Fertilizing",
            subtitle: "Nutrient feeding cycles",
            symbolName: "leaf.fill",
            startsSelected: false
        ),
        ReminderKind(
            id: GardenMockIDs.reminderCare,
            title: "General Plant Care",
            subtitle: "Pruning, misting & rotating",
            symbolName: "scissors",
            startsSelected: true
        )
    ]

    static var homePlants: [Plant] {
        GardenMockPlants.all.filter { plant in
            plant.home != nil
        }
    }
}

enum GardenTimeFormat {
    static func clock(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "hh:mm a"
        return formatter.string(from: date).uppercased()
    }

    static func nineAM() -> Date {
        var parts = DateComponents()
        parts.hour = 9
        parts.minute = 0
        return Calendar.current.date(from: parts) ?? Date()
    }
}
