import Foundation

enum GardenMockIDs {
    static let money = GardenMockIDs.value("AAAAAAAA-0001-4000-8000-000000000001")
    static let snake = GardenMockIDs.value("AAAAAAAA-0002-4000-8000-000000000002")
    static let olive = GardenMockIDs.value("AAAAAAAA-0003-4000-8000-000000000003")
    static let peace = GardenMockIDs.value("AAAAAAAA-0004-4000-8000-000000000004")
    static let monstera = GardenMockIDs.value("AAAAAAAA-0005-4000-8000-000000000005")
    static let aloe = GardenMockIDs.value("AAAAAAAA-0006-4000-8000-000000000006")
    static let wishMonstera = GardenMockIDs.value("BBBBBBBB-0001-4000-8000-000000000001")
    static let wishAloe = GardenMockIDs.value("BBBBBBBB-0002-4000-8000-000000000002")
    static let menuWishlist = GardenMockIDs.value("CCCCCCCC-0001-4000-8000-000000000001")
    static let menuReminders = GardenMockIDs.value("CCCCCCCC-0002-4000-8000-000000000002")
    static let menuSettings = GardenMockIDs.value("CCCCCCCC-0003-4000-8000-000000000003")
    static let menuLocation = GardenMockIDs.value("CCCCCCCC-0004-4000-8000-000000000004")
    static let menuAccount = GardenMockIDs.value("CCCCCCCC-0005-4000-8000-000000000005")
    static let menuHelp = GardenMockIDs.value("CCCCCCCC-0006-4000-8000-000000000006")
    static let reminderWater = GardenMockIDs.value("DDDDDDDD-0001-4000-8000-000000000001")
    static let reminderFeed = GardenMockIDs.value("DDDDDDDD-0002-4000-8000-000000000002")
    static let reminderCare = GardenMockIDs.value("DDDDDDDD-0003-4000-8000-000000000003")

    static func value(_ text: String) -> UUID {
        UUID(uuidString: text) ?? UUID()
    }

    static func tip(_ plant: UUID, index: Int) -> UUID {
        let suffix = String(format: "%02d", index)
        let body = plant.uuidString.dropLast(2) + suffix
        return UUID(uuidString: String(body)) ?? UUID()
    }
}
