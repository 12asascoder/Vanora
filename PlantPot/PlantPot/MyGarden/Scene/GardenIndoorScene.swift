import SwiftUI

// MARK: - Indoor layout

/// Soft living-room placements for plants kept indoors.
enum IndoorLayout {
    /// Room units: 100 wide × 120 tall.
    static let sceneWidth: CGFloat = 100
    static let sceneHeight: CGFloat = 120

    /// Matches `LivingRoomWindow` fractions so the first plant sits on the sill ledge.
    static let windowMinX: CGFloat = 0.40
    static let windowMinY: CGFloat = 0.10
    static let windowWidth: CGFloat = 0.38
    static let windowHeight: CGFloat = 0.28

    /// Pot feet rest on the sill board just under the glass.
    static var windowSill: ScenePoint {
        let sillX = Double((windowMinX + windowWidth * 0.55) * sceneWidth)
        // Glass bottom is 0.38 of the room; sill board sits a hair below that.
        let sillY = Double((windowMinY + windowHeight) * sceneHeight + 1.2)
        return ScenePoint(xUnits: sillX, yUnits: sillY)
    }

    /// Window sill first, then shelf, sofa, floor, table, corner.
    static var slots: [ScenePoint] {
        [
            windowSill,
            ScenePoint(xUnits: 20, yUnits: 34),
            ScenePoint(xUnits: 86, yUnits: 62),
            ScenePoint(xUnits: 88, yUnits: 84),
            ScenePoint(xUnits: 48, yUnits: 76),
            ScenePoint(xUnits: 24, yUnits: 94)
        ]
    }

    private static let labels = [
        "Living room · window sill",
        "Living room · shelf",
        "Living room · by the sofa",
        "Living room · floor",
        "Living room · coffee table",
        "Living room · corner"
    ]

    /// Window plant stays compact so the pot reads on the sill, not mid-glass.
    private static let scales: [Double] = [0.88, 0.9, 1.05, 1.25, 0.85, 1.1]

    /// Same foot as outdoor sprites (`GardenPlantSprite`).
    static let footAnchor = UnitPoint(x: 0.5, y: 0.9286)

    static func placement(for index: Int) -> IndoorPlacement {
        let slot = slots[index % slots.count]
        return IndoorPlacement(
            base: slot,
            tagY: slot.yUnits - 12,
            label: labels[index % labels.count],
            scale: scales[index % scales.count]
        )
    }
}

/// Where an indoor plant sits in the living-room scene.
struct IndoorPlacement: Sendable {
    let base: ScenePoint
    let tagY: Double
    let label: String
    var scale: Double = 1
}

// MARK: - Indoor scene

/// Illustrated living room with the user's indoor plants.
struct GardenIndoorScene: View {
    let size: CGSize
    let plants: [GardenPlant]
    let selectedPlantID: GardenPlant.ID?
    var weather: GardenWeatherMood = .sunny
    var newlyAddedPlantID: GardenPlant.ID?
    var onClearNewlyAdded: () -> Void = {}
    let onSelect: (GardenPlant) -> Void
    let onBackgroundTap: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.gardenAnimationsEnabled) private var animationsEnabled
    @Environment(\.gardenSceneActive) private var sceneActive
    @State private var hasAppeared = false

    private var isStill: Bool { reduceMotion || !animationsEnabled || !sceneActive }

    var body: some View {
        TimelineView(GardenAnim.sceneClock(paused: isStill)) { timeline in
            let time = GardenAnim.sceneTime(from: timeline.date, paused: isStill)
            // Must be a ZStack — bare builder siblings were laid out off-screen and clipped.
            ZStack(alignment: .topLeading) {
                GardenLivingRoomArt(size: size, weather: weather, time: time)
                plantLayer(time: time)
            }
            .frame(width: size.width, height: size.height)
        }
        .frame(width: size.width, height: size.height)
        .clipped()
        .contentShape(Rectangle())
        .onTapGesture(perform: onBackgroundTap)
        .animation(GardenAnim.weather, value: weather)
        .onAppear {
            hasAppeared = false
            withAnimation(GardenAnim.lush) {
                hasAppeared = true
            }
        }
    }

    private func plantLayer(time: Double) -> some View {
        ForEach(Array(plants.enumerated()), id: \.element.id) { index, plant in
            let place = IndoorLayout.placement(for: index)
            indoorPlant(plant: plant, place: place, index: index, time: time)
        }
    }

    private func indoorPlant(
        plant: GardenPlant,
        place: IndoorPlacement,
        index: Int,
        time: Double
    ) -> some View {
        let unitX = size.width / IndoorLayout.sceneWidth
        let unitY = size.height / IndoorLayout.sceneHeight
        let drawnScale = place.scale
        let unitHeight = 11.5 * drawnScale
        let frame = CGSize(width: 1.8 * unitHeight * unitX, height: 1.4 * unitHeight * unitY)
        let foot = IndoorLayout.footAnchor
        // `position` is the view centre — place it so the pot foot lands on `base`.
        let footY = CGFloat(place.base.yUnits) * unitY
        let center = CGPoint(
            x: CGFloat(place.base.xUnits) * unitX,
            y: footY - frame.height * (foot.y - 0.5)
        )
        let sway = isStill ? 0 : 1.2 * GardenMotion.swing(time, period: 3.8, offset: Double(index) * 0.8)
        let isSelected = plant.id == selectedPlantID
        let isNewlyAdded = plant.id == newlyAddedPlantID
        return Button {
            onSelect(plant)
        } label: {
            ZStack(alignment: .topTrailing) {
                if isNewlyAdded {
                    PlantRippleHighlightView(
                        diameter: max(frame.width, frame.height) * 0.9,
                        onFinished: onClearNewlyAdded
                    )
                    .position(x: frame.width / 2, y: frame.height * 0.5)
                }
                Image(plant.artName)
                    .resizable()
                    .frame(width: frame.width, height: frame.height)
                    .rotationEffect(.degrees(sway), anchor: foot)
                    .scaleEffect(hasAppeared ? 1 : 0.2, anchor: foot)
                    .opacity(hasAppeared ? 1 : 0)
                Circle()
                    .fill(plant.health.tint)
                    .frame(width: 12, height: 12)
                    .overlay(Circle().stroke(Color.white, lineWidth: 2))
                    .offset(x: 4, y: 4)
                    .opacity(hasAppeared ? 1 : 0)
            }
            .shadow(
                color: isSelected ? GardenPalette.sunlight.opacity(0.75) : Color.black.opacity(0.12),
                radius: isSelected ? 10 : 5,
                y: 3
            )
        }
        .buttonStyle(.plain)
        .position(center)
        .zIndex(20 + Double(index))
        .accessibilityLabel("\(plant.name), \(plant.health.title)")
    }
}

// MARK: - Stepping inside

/// Full-screen flare while the camera moves from the yard into the cottage.
struct GardenSteppingInsideOverlay: View {
    var body: some View {
        ZStack {
            RadialGradient(
                colors: [
                    Color.white.opacity(0.95),
                    Color(gardenHex: 0xFFE8A8).opacity(0.75),
                    Color(gardenHex: 0xF7E8C8).opacity(0.35),
                    Color.clear
                ],
                center: UnitPoint(x: 0.22, y: 0.28),
                startRadius: 10,
                endRadius: 420
            )
            .ignoresSafeArea()
            VStack {
                Spacer()
                Text("Stepping inside…")
                    .font(GardenFont.rounded(22))
                    .foregroundStyle(GardenPalette.ink)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 12)
                    .background(.ultraThinMaterial, in: Capsule())
                    .padding(.bottom, 120)
            }
        }
        .allowsHitTesting(false)
        .transition(.opacity.animation(GardenAnim.soft))
    }
}

#Preview("Indoor room") {
    GardenIndoorScene(
        size: CGSize(width: 390, height: 780),
        plants: GardenPlant.samples.filter { !$0.isOutdoors && !$0.isInClinic },
        selectedPlantID: nil,
        weather: .rainy,
        onSelect: { _ in },
        onBackgroundTap: {}
    )
}
