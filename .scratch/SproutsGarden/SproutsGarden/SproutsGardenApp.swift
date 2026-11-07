import SwiftUI

@main
struct SproutsGardenApp: App {
    var body: some Scene {
        WindowGroup {
            GardenAnimationView()
                .statusBarHidden(false)
        }
    }
}
