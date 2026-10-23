import Foundation

enum GardenRoute: Hashable {
    case profile
    case wishlist
    case reminders
    case plant(UUID)
}
