import SwiftData
import SwiftUI

@main
struct SproutsApp: App {
    @State private var store: AppStore
    private let container: ModelContainer?

    init() {
        let monitor = NetworkMonitor.shared
        monitor.start()
        _store = State(initialValue: AppStore(networkMonitor: monitor))
        container = try? Persistence.container()
    }

    var body: some Scene {
        WindowGroup {
            if let container {
                RootView(store: store)
                    .modelContainer(container)
            } else {
                ErrorStateView(
                    message: "\(SproutConstants.appName) could not open local storage on this device.",
                    retry: {}
                )
                .sproutScreen()
            }
        }
    }
}
