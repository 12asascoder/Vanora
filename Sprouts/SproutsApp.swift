import SwiftUI

@main
struct SproutsApp: App {
    @State private var auth = AuthSessionModel()
    @State private var doctor = DoctorModel()

    var body: some Scene {
        WindowGroup {
            RootView(auth: auth, doctor: doctor)
                .preferredColorScheme(.light)
        }
    }
}
