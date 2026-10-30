import SwiftUI

private struct FertilizerNavigationPathKey: EnvironmentKey {
    static let defaultValue: Binding<NavigationPath>? = nil
}

extension EnvironmentValues {
    var fertilizerNavigationPath: Binding<NavigationPath>? {
        get {
            self[FertilizerNavigationPathKey.self]
        }
        set {
            self[FertilizerNavigationPathKey.self] = newValue
        }
    }
}
