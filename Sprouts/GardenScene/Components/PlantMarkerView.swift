import SwiftUI

/// Carries the on-screen bounds of the selected plant up to the root view (for the floating label).
struct SelectedPlantKey: PreferenceKey {
    static let defaultValue: Anchor<CGRect>? = nil
    static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) {
        value = nextValue() ?? value
    }
}

/// An interactive plant placed in the scene: illustration, taps, selection, accessibility.
/// Plants stay fully grown — no sprout in/out growth loops.
struct PlantMarkerView: View {
    @EnvironmentObject private var store: GardenStore

    var plantID: String?
    /// Used for decorative demo plants that are not in `GardenStore`.
    var plantSnapshot: SceneGardenPlant?
    var unit: CGFloat
    var isInteractive: Bool = true

    var body: some View {
        if let plant = resolvedPlant {
            marker(for: plant)
        }
    }

    private var resolvedPlant: SceneGardenPlant? {
        if let plantID, let live = store.plant(plantID) {
            return live
        }
        return plantSnapshot
    }

    private func marker(for plant: SceneGardenPlant) -> some View {
        let selected = isInteractive && store.selectedID == plant.id
        let size = GardenLayout.plantSize * plant.scale * unit

        return ZStack(alignment: .bottom) {
            if selected {
                SelectionHalo(size: size)
            }
            PlantIllustrationView(
                kind: plant.kind,
                status: plant.status,
                height: size,
                growth: 1,
                base: plant.potted ? .pot : .soil,
                phase: plant.phase
            )
        }
        .frame(width: size, height: size, alignment: .bottom)
        .scaleEffect(selected ? 1.1 : 1, anchor: .bottom)
        .animation(.easeInOut(duration: 0.2), value: selected)
        .contentShape(Rectangle())
        .onTapGesture {
            guard isInteractive else { return }
            store.toggleSelection(plant.id)
        }
        .anchorPreference(key: SelectedPlantKey.self, value: .bounds) {
            selected ? $0 : nil
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(plant.accessibilityText)
        .accessibilityHint(selected ? "Double tap to deselect" : "Double tap to select")
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
        .accessibilityHidden(isInteractive == false)
        .position(x: plant.position.x * unit, y: plant.position.y * unit - size / 2 + size * 0.04)
    }
}

/// Soft ring on the ground under the selected plant.
private struct SelectionHalo: View {
    let size: CGFloat

    var body: some View {
        Ellipse()
            .stroke(Palette.cream, lineWidth: 1.6)
            .background(Ellipse().fill(Palette.sun.opacity(0.35)))
            .frame(width: size * 0.95, height: size * 0.3)
            .opacity(0.85)
            .offset(y: size * 0.05)
    }
}
