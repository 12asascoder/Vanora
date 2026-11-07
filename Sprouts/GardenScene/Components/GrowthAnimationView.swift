import SwiftUI

/// Static plant illustration (growth loops removed — plants stay fully grown).
struct GrowthAnimationView: View {
    let kind: PlantKind
    var status: PlantStatus = .healthy
    var height: CGFloat = 60
    var base: PlantBase = .soil
    var phase: Double = 0
    var growDuration: Double = 7
    var holdDuration: Double = 4

    var body: some View {
        PlantIllustrationView(
            kind: kind,
            status: status,
            height: height,
            growth: 1,
            base: base,
            phase: phase
        )
    }
}
