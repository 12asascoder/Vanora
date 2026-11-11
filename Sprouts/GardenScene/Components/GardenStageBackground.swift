import SwiftUI

/// Full-bleed garden scenery used as background art (Home, Garden, onboarding stills).
/// Pass `isAnimated: false` on Home and onboarding so ambient motion lives only on
/// splash / My Garden / Doctor / Fertiliser.
struct GardenStageBackground: View {
    @ObservedObject var store: GardenStore
    var moment: GardenCameraMoment = .overview
    var allowsInteraction: Bool = false
    var isAnimated: Bool = true
    var washOpacity: Double = 0.42
    var showsLegend: Bool = false

    var body: some View {
        ZStack {
            GardenAnimationView(
                store: store,
                moment: moment,
                showsLegend: showsLegend,
                allowsInteraction: allowsInteraction,
                contentMode: .fill
            )
            .environment(\.gardenAnimates, isAnimated)
            .accessibilityHidden(allowsInteraction == false)
            // Flatten static backgrounds into one layer so scroll/chrome stays fluid.
            .drawingGroup(opaque: isAnimated == false)

            if washOpacity > 0.001 {
                LinearGradient(
                    colors: [
                        PlantPotChrome.cream.opacity(washOpacity * 0.45),
                        PlantPotChrome.cream.opacity(washOpacity * 0.7),
                        PlantPotChrome.cream.opacity(min(washOpacity + 0.08, 0.55))
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea()
    }
}

extension View {
    func gardenScreen() -> some View {
        frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(PlantPotChrome.cream.ignoresSafeArea())
    }

    /// Static garden scenery + cream wash for secondary screens (Profile, detail, settings).
    func plantPotStageScreen(washOpacity: Double = 0.62) -> some View {
        modifier(PlantPotStageScreenModifier(washOpacity: washOpacity))
    }
}

private struct PlantPotStageScreenModifier: ViewModifier {
    @EnvironmentObject private var gardenStore: GardenStore
    var washOpacity: Double

    func body(content: Content) -> some View {
        ZStack {
            GardenStageBackground(
                store: gardenStore,
                moment: .overview,
                allowsInteraction: false,
                isAnimated: false,
                washOpacity: washOpacity
            )
            content
        }
        .environment(\.gardenAnimates, false)
        .environment(\.gardenAmbientPaused, true)
        .gardenScreen()
    }
}
