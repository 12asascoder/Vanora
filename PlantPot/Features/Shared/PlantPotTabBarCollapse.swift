import SwiftUI

/// How far the floating tab bar has collapsed (0 = full bar, 1 = corner pill).
struct PlantPotTabBarCollapseKey: PreferenceKey {
    static var defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

private struct PlantPotTabBarScrollSpace: EnvironmentKey {
    static let defaultValue: String = "plantPotTabBarScroll"
}

extension EnvironmentValues {
    var plantPotTabBarScrollSpace: String {
        get { self[PlantPotTabBarScrollSpace.self] }
        set { self[PlantPotTabBarScrollSpace.self] = newValue }
    }
}

extension View {
    /// Reports vertical scroll so the Liquid Glass tab bar can shrink into a corner pill.
    func reportsTabBarCollapse(threshold: CGFloat = 72) -> some View {
        modifier(PlantPotTabBarCollapseReporter(threshold: threshold))
    }
}

private struct PlantPotTabBarCollapseReporter: ViewModifier {
    var threshold: CGFloat
    @Environment(\.plantPotTabBarScrollSpace) private var spaceName

    func body(content: Content) -> some View {
        content
            .background {
                GeometryReader { geo in
                    let minY = geo.frame(in: .named(spaceName)).minY
                    Color.clear.preference(
                        key: PlantPotTabBarCollapseKey.self,
                        value: min(1, max(0, -minY / max(threshold, 1)))
                    )
                }
            }
    }
}
