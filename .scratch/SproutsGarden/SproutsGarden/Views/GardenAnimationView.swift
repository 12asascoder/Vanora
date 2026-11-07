import SwiftUI

/// Root of the garden: lays the whole illustrated scene (100 × 150 scene units) out to fit any
/// screen, stacks the layers back-to-front, handles deselection and shows the floating plant label.
struct GardenAnimationView: View {
    @StateObject private var store = GardenStore()

    var body: some View {
        GeometryReader { geo in
            let unit = max(1, min(geo.size.width / GardenLayout.sceneWidth,
                                  geo.size.height / GardenLayout.sceneHeight))
            let sceneW = unit * GardenLayout.sceneWidth
            let sceneH = unit * GardenLayout.sceneHeight
            let topPad = max(0, (geo.size.height - sceneH) / 2)

            ZStack(alignment: .top) {
                // Sky above and lawn below the scene, so any screen shape is filled seamlessly.
                VStack(spacing: 0) {
                    Palette.skyTop.frame(height: topPad + 1)
                    Palette.grassMid
                }
                .ignoresSafeArea()

                scene(unit: unit)
                    .frame(width: sceneW, height: sceneH)
                    .clipped()
                    .offset(y: topPad)
                    .overlay(alignment: .bottom) { legend.padding(.bottom, 10) }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .top)
        }
        .environmentObject(store)
        .ignoresSafeArea()
    }

    // MARK: Scene

    private func scene(unit: CGFloat) -> some View {
        ZStack {
            GardenBackdropView(unit: unit)
            GardenPathView()
            CottageView()

            ForEach(GardenLayout.pottedPlants) { plant in
                PlantMarkerView(plantID: plant.id, unit: unit)
            }

            GardenBedsView(unit: unit)
            FertilizerStationView()
            GardenForegroundView(unit: unit)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.easeOut(duration: 0.25)) { store.clearSelection() }
        }
        .overlayPreferenceValue(SelectedPlantKey.self) { anchor in
            GeometryReader { proxy in
                if let anchor, let plant = store.selected {
                    let r = proxy[anchor]
                    let above = r.minY > 90
                    PlantLabelView(plant: plant) {
                        withAnimation(.easeInOut(duration: 0.4)) { store.giveCare(to: plant.id) }
                    }
                    .position(x: min(max(r.midX, 70), proxy.size.width - 70),
                              y: above ? r.minY - 30 : r.maxY + 46)
                    .transition(.scale(scale: 0.8, anchor: .bottom).combined(with: .opacity))
                    .id(plant.id)
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: store.selectedID)
        }
    }

    // MARK: Legend

    private var legend: some View {
        HStack(spacing: 12) {
            ForEach(PlantStatus.allCases) { s in
                HStack(spacing: 5) {
                    Circle().fill(s.dotColor).frame(width: 7, height: 7)
                    Text(s.title)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundColor(Palette.ink.opacity(0.8))
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 7)
        .background(Capsule().fill(Palette.cream.opacity(0.92))
            .overlay(Capsule().stroke(Palette.woodLight.opacity(0.6), lineWidth: 0.7)))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Legend: thriving, needs care, recovering. Tap a plant to see its name.")
    }
}

struct GardenAnimationView_Previews: PreviewProvider {
    static var previews: some View {
        GardenAnimationView()
    }
}
