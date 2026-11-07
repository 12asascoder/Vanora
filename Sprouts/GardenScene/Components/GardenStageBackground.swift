import SwiftUI

/// Persistent full-bleed garden stage used behind app screens.
struct GardenStageBackground: View {
    @ObservedObject var store: GardenStore
    var moment: GardenCameraMoment = .overview
    var allowsInteraction: Bool = false
    var washOpacity: Double = 0.42

    var body: some View {
        ZStack {
            GardenAnimationView(
                store: store,
                moment: moment,
                showsLegend: false,
                allowsInteraction: allowsInteraction,
                contentMode: .fill
            )
            .accessibilityHidden(allowsInteraction == false)

            // Soft readable wash — keeps scenery visible while cards stay legible.
            LinearGradient(
                colors: [
                    Palette.skyTop.opacity(washOpacity * 0.35),
                    Palette.cream.opacity(washOpacity),
                    Palette.cream.opacity(min(washOpacity + 0.2, 0.78))
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }
}

extension View {
    /// Cream/sky screen base for garden chrome (replaces lime `sproutScreen` where applied).
    func gardenScreen() -> some View {
        frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Palette.skyTop.ignoresSafeArea())
    }
}
