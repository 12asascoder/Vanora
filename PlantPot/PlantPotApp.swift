import SwiftUI

@main
struct PlantPotApp: App {
    @State private var app = AppModel()

    var body: some Scene {
        WindowGroup {
            #if DEBUG
            if ProcessInfo.processInfo.environment["INDOOR_DEMO"] != nil {
                ZZDebugIndoorDemo()
            } else {
                RootView(app: app)
            }
            #else
            RootView(app: app)
            #endif
        }
    }
}
