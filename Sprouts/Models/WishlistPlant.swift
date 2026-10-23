import Foundation

struct WishlistPlant: Identifiable, Hashable {
    var id: UUID
    var plantID: UUID
    var name: String
    var category: String
    var summary: String
    var lightInfo: String
    var imageName: String
    var symbolName: String
    var fallbackHue: Double
}

struct ReminderKind: Identifiable, Hashable {
    var id: UUID
    var title: String
    var subtitle: String
    var symbolName: String
    var startsSelected: Bool
}
