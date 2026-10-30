import SwiftUI
import Combine

@MainActor
final class SproutsNavigation: ObservableObject {
    @Published var path = NavigationPath()

    func returnToFertilizer() {
        path = NavigationPath()
    }
}
