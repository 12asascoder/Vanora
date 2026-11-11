import SwiftUI

/// Root of the garden: lays the whole illustrated scene (100 × 150 scene units) out to fill any
/// screen edge-to-edge, stacks the layers back-to-front, handles deselection and shows labels.
struct GardenAnimationView: View {
    @ObservedObject var store: GardenStore
    var moment: GardenCameraMoment = .overview
    var showsLegend: Bool = true
    var allowsInteraction: Bool = true
    /// `.fill` expands scenery to the whole screen (reference look). `.fit` letterboxes.
    var contentMode: ContentMode = .fill

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.gardenAnimates) private var gardenAnimates
    @Environment(\.gardenAmbientPaused) private var gardenAmbientPaused

    private var motionAllowed: Bool {
        GardenMotion.allowed(animates: gardenAnimates, paused: gardenAmbientPaused, reduceMotion: reduceMotion)
    }

    var body: some View {
        GeometryReader { geo in
            let unit: CGFloat = {
                let byWidth = geo.size.width / GardenLayout.sceneWidth
                let byHeight = geo.size.height / GardenLayout.sceneHeight
                switch contentMode {
                case .fill:
                    return max(1, max(byWidth, byHeight))
                case .fit:
                    return max(1, min(byWidth, byHeight))
                @unknown default:
                    return max(1, max(byWidth, byHeight))
                }
            }()
            let sceneW = unit * GardenLayout.sceneWidth
            let sceneH = unit * GardenLayout.sceneHeight

            ZStack {
                // Bleed fill so safe-area edges never flash a flat colour.
                Palette.skyTop
                Palette.grassMid
                    .frame(maxHeight: .infinity, alignment: .bottom)

                scene(unit: unit)
                    .frame(width: sceneW, height: sceneH)
                    // Framing always applies; only the transition is gated by ambient motion.
                    .scaleEffect(moment.scale, anchor: moment.anchor)
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .overlay(alignment: .bottom) {
                        if showsLegend {
                            legend
                                .padding(.bottom, geo.safeAreaInsets.bottom + 10)
                        }
                    }
                    .animation(
                        motionAllowed
                            ? .easeInOut(duration: 0.35)
                            : nil,
                        value: moment
                    )
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .environmentObject(store)
        .ignoresSafeArea()
        .accessibilityHidden(false)
    }

    // MARK: Scene

    private func scene(unit: CGFloat) -> some View {
        ZStack {
            GardenBackdropView(unit: unit)
            GardenPathView()
            CottageView()

            ForEach(visiblePottedPlants) { plant in
                let live = store.plant(plant.id) != nil
                PlantMarkerView(
                    plantID: live ? plant.id : nil,
                    plantSnapshot: live ? nil : plant,
                    unit: unit,
                    isInteractive: live && allowsInteraction
                )
                .allowsHitTesting(allowsInteraction && live)
            }

            GardenBedsView(unit: unit, useDemoWhenEmpty: allowsInteraction == false)
                .allowsHitTesting(allowsInteraction)

            // In-scene board only on interactive My Garden — not on decorative washes.
            if store.isEmpty && allowsInteraction {
                EmptyGardenBoard(unit: unit)
                    .transition(.opacity.combined(with: .scale(scale: 0.92)))
                    .allowsHitTesting(false)
            }

            FertilizerStationView()
            GardenForegroundView(unit: unit)
        }
        .animation(.easeInOut(duration: 0.25), value: store.isEmpty)
        .contentShape(Rectangle())
        .onTapGesture {
            guard allowsInteraction else { return }
            withAnimation(.easeOut(duration: 0.25)) { store.clearSelection() }
        }
        .overlayPreferenceValue(SelectedPlantKey.self) { anchor in
            GeometryReader { proxy in
                if allowsInteraction, let anchor, let plant = store.selected {
                    let bounds = proxy[anchor]
                    let above = bounds.minY > 90
                    PlantLabelView(plant: plant) {
                        withAnimation(.easeInOut(duration: 0.4)) { store.giveCare(to: plant.id) }
                    }
                    .position(
                        x: min(max(bounds.midX, 70), proxy.size.width - 70),
                        y: above ? bounds.minY - 30 : bounds.maxY + 46
                    )
                    .transition(.scale(scale: 0.8, anchor: .bottom).combined(with: .opacity))
                    .id(plant.id)
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: store.selectedID)
        }
    }

    private var visiblePottedPlants: [SceneGardenPlant] {
        if store.pottedPlants.isEmpty == false { return store.pottedPlants }
        if allowsInteraction == false && store.isEmpty {
            return GardenLayout.pottedPlants
        }
        return []
    }

    // MARK: Legend

    private var legend: some View {
        HStack(spacing: 12) {
            ForEach(PlantStatus.allCases) { status in
                HStack(spacing: 5) {
                    Circle().fill(status.dotColor).frame(width: 7, height: 7)
                    Text(status.title)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundColor(Palette.ink.opacity(0.8))
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 7)
        .background(
            Capsule().fill(Palette.cream.opacity(0.92))
                .overlay(Capsule().stroke(Palette.woodLight.opacity(0.6), lineWidth: 0.7))
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Legend: thriving, needs care, recovering. Tap a plant to see its name.")
    }
}

struct GardenAnimationView_Previews: PreviewProvider {
    static var previews: some View {
        GardenAnimationView(store: GardenStore())
    }
}
