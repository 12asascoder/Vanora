import SwiftUI

/// Carries the on-screen bounds of the selected plant up to the root view (for the floating label).
struct SelectedPlantKey: PreferenceKey {
    static let defaultValue: Anchor<CGRect>? = nil
    static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) {
        value = nextValue() ?? value
    }
}

/// An interactive plant placed in the scene: draws the illustration, handles taps, selection
/// animation, intro growth and accessibility. `unit` is points per scene unit.
struct PlantMarkerView: View {
    @EnvironmentObject private var store: GardenStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let plantID: String
    let unit: CGFloat

    @State private var grown = false

    var body: some View {
        if let plant = store.plant(plantID) {
            marker(for: plant)
        }
    }

    private func marker(for plant: SceneGardenPlant) -> some View {
        let selected = store.selectedID == plant.id
        let size = GardenLayout.plantSize * plant.scale * unit
        let intro: Animation? = reduceMotion ? nil : .easeOut(duration: 1.9).delay(0.15 + plant.phase * 0.35)

        return ZStack(alignment: .bottom) {
            if selected {
                SelectionHalo(size: size)
                    .transition(.opacity)
            }
            if plant.loopsGrowth {
                GrowthAnimationView(kind: plant.kind, status: plant.status, height: size,
                                    base: plant.potted ? .pot : .soil, phase: plant.phase)
            } else {
                PlantIllustrationView(kind: plant.kind, status: plant.status, height: size,
                                      growth: grown ? 1 : 0, base: plant.potted ? .pot : .soil,
                                      phase: plant.phase)
            }
        }
        .frame(width: size, height: size, alignment: .bottom)
        .scaleEffect(selected ? 1.1 : 1, anchor: .bottom)
        .animation(.spring(response: 0.45, dampingFraction: 0.55), value: selected)
        .animation(intro, value: grown)
        .contentShape(Rectangle())
        .onTapGesture { store.toggleSelection(plant.id) }
        .anchorPreference(key: SelectedPlantKey.self, value: .bounds) { selected ? $0 : nil }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(plant.accessibilityText)
        .accessibilityHint(selected ? "Double tap to deselect" : "Double tap to select")
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
        .position(x: plant.position.x * unit, y: plant.position.y * unit - size / 2 + size * 0.04)
        .onAppear { grown = true }
    }
}

/// Soft ring on the ground under the selected plant that gently breathes.
private struct SelectionHalo: View {
    let size: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var breathe = false

    var body: some View {
        Ellipse()
            .stroke(Palette.cream, lineWidth: 1.6)
            .background(Ellipse().fill(Palette.sun.opacity(0.35)))
            .frame(width: size * 0.95, height: size * 0.3)
            .scaleEffect(reduceMotion ? 1 : (breathe ? 1.08 : 0.96))
            .opacity(reduceMotion ? 0.85 : (breathe ? 0.95 : 0.7))
            .offset(y: size * 0.05)
            .animation(
                reduceMotion ? nil : .easeInOut(duration: 1.6).repeatForever(autoreverses: true),
                value: breathe
            )
            .onAppear {
                if reduceMotion == false { breathe = true }
            }
    }
}
