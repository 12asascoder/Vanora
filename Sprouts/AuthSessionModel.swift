import Foundation

@Observable
final class AuthSessionModel {
    var isSignedIn = false
    var hasCompletedOnboarding = false
    var hasLeftSplash = false
    var userName = ""
    var email = ""
    var appleUserId: String?

    var showsOnboarding: Bool {
        hasCompletedOnboarding == false
    }

    var showsMainApp: Bool {
        hasCompletedOnboarding
    }
}
