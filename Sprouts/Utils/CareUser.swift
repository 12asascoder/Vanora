import Foundation

enum CareUser {
    private static let key = "sprout.careUserId"

    static var id: String {
        if let existing = UserDefaults.standard.string(forKey: key), existing.isEmpty == false {
            return existing
        }
        let created = UUID().uuidString
        UserDefaults.standard.set(created, forKey: key)
        return created
    }
}
