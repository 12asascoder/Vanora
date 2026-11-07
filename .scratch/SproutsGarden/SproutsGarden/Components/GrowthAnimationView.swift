import SwiftUI

/// Reusable growth animation: a tiny sprout unfurls into a full plant, holds, then gently resets.
/// Drop it anywhere a species should be shown growing; it loops on its own.
struct GrowthAnimationView: View {
    let kind: PlantKind
    var status: PlantStatus = .healthy
    var height: CGFloat = 60
    var base: PlantBase = .soil
    var phase: Double = 0
    var growDuration: Double = 7
    var holdDuration: Double = 4

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var growth: Double = 0.06

    var body: some View {
        PlantIllustrationView(kind: kind, status: status, height: height,
                              growth: growth, base: base, phase: phase)
            .task { await loop() }
    }

    @MainActor private func loop() async {
        if reduceMotion {
            growth = 1
            return
        }
        while !Task.isCancelled {
            withAnimation(.easeInOut(duration: growDuration)) { growth = 1 }
            try? await Task.sleep(nanoseconds: UInt64((growDuration + holdDuration) * 1_000_000_000))
            if Task.isCancelled { break }
            withAnimation(.easeInOut(duration: 1.4)) { growth = 0.06 }
            try? await Task.sleep(nanoseconds: 2_400_000_000)
        }
    }
}
