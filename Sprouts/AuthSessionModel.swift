import Foundation

@Observable
final class AuthSessionModel {
    var displayName = ""
    var isSignedIn = false

    func apply(name: String, signedIn: Bool) {
        displayName = name
        isSignedIn = signedIn
    }
}
