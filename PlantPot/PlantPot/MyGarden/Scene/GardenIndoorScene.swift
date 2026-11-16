import SwiftUI

// MARK: - Indoor layout

/// Fixed spots in the living room, as fractions of the scene size.
struct IndoorSpot: Sendable {
    /// Where the pot foot rests.
    let footX: CGFloat
    let footY: CGFloat
    /// Drawn art width as a fraction of scene width.
    let width: CGFloat
    let label: String
    /// Low spots show their card at the top so it doesn't cover the plant.
    var cardOnTop = false
    /// Size of the empty "+" spot, in points.
    var emptySize = CGSize(width: 26, height: 26)
    /// Pot colour for a plant on this spot.
    var pot: UInt32 = 0xF4F0E8
}

enum IndoorLayout {
    /// Fill order: shelf, hanging planter, stand, floor corners, then the spare spots.
    static let spots: [IndoorSpot] = [
        IndoorSpot(footX: 0.135, footY: 0.372, width: 0.28, label: "Wall shelf"),
        IndoorSpot(footX: 0.905, footY: 0.345, width: 0.2, label: "Hanging planter", pot: 0xD98A62),
        IndoorSpot(footX: 0.912, footY: 0.452, width: 0.17, label: "Plant stand", pot: 0xF2C3B5),
        IndoorSpot(footX: 0.912, footY: 0.547, width: 0.17, label: "Plant stand"),
        IndoorSpot(
            footX: 0.145, footY: 0.905, width: 0.42, label: "Floor · left corner",
            cardOnTop: true, emptySize: CGSize(width: 70, height: 50)
        ),
        IndoorSpot(
            footX: 0.86, footY: 0.905, width: 0.44, label: "Floor · right corner",
            cardOnTop: true, emptySize: CGSize(width: 50, height: 36), pot: 0xD98A62
        ),
        IndoorSpot(footX: 0.28, footY: 0.372, width: 0.22, label: "Wall shelf", pot: 0xF2C3B5),
        IndoorSpot(footX: 0.912, footY: 0.642, width: 0.17, label: "Plant stand"),
        IndoorSpot(footX: 0.71, footY: 0.754, width: 0.16, label: "Coffee table", cardOnTop: true)
    ]

    /// Same foot as the plant art (`GardenPlantSprite`).
    static let footAnchor = UnitPoint(x: 0.5, y: 0.9286)

    static func spot(for index: Int) -> IndoorSpot {
        spots[index % spots.count]
    }
}

// MARK: - Indoor scene

/// Illustrated living room with the user's indoor plants on fixed spots.
struct GardenIndoorScene: View {
    let size: CGSize
    let plants: [GardenPlant]
    let selectedPlantID: GardenPlant.ID?
    var weather: GardenWeatherMood = .sunny
    var newlyAddedPlantID: GardenPlant.ID?
    var onClearNewlyAdded: () -> Void = {}
    var onAddPlant: () -> Void = {}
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
            ZStack(alignment: .topLeading) {
                GardenLivingRoomArt(size: size, weather: weather, time: time)
                emptySpots
                ForEach(Array(plants.enumerated()), id: \.element.id) { index, plant in
                    indoorPlant(plant, spot: IndoorLayout.spot(for: index), index: index, time: time)
                }
            }
            .frame(width: size.width, height: size.height)
        }
        .frame(width: size.width, height: size.height)
        .clipped()
        .contentShape(Rectangle())
        .onTapGesture(perform: onBackgroundTap)
        .animation(GardenAnim.weather, value: weather)
        .animation(GardenAnim.snappy, value: selectedPlantID)
        .onAppear {
            hasAppeared = false
            withAnimation(GardenAnim.lush) {
                hasAppeared = true
            }
        }
    }

    // MARK: Empty spots

    private var emptySpots: some View {
        ForEach(plants.count..<max(plants.count, IndoorLayout.spots.count), id: \.self) { index in
            let spot = IndoorLayout.spots[index]
            Button(action: onAddPlant) {
                IndoorEmptySpot(size: spot.emptySize)
            }
            .buttonStyle(GardenPressStyle())
            .position(
                x: spot.footX * size.width,
                y: spot.footY * size.height - spot.emptySize.height / 2 - 2
            )
            .opacity(selectedPlantID == nil ? 1 : 0.5)
            .accessibilityLabel("Add a plant to the \(spot.label.lowercased())")
        }
    }

    // MARK: Plants

    private func indoorPlant(_ plant: GardenPlant, spot: IndoorSpot, index: Int, time: Double) -> some View {
        let width = spot.width * size.width
        let frame = CGSize(width: width, height: width * 140 / 180)
        let foot = IndoorLayout.footAnchor
        let potSize = CGSize(width: frame.width * 0.36, height: frame.width * 0.36 * 0.78)
        let potBottom = spot.footY * size.height
        // The art's soil sits just inside the pot rim.
        let artFoot = potBottom - potSize.height * 0.78
        let center = CGPoint(x: spot.footX * size.width, y: artFoot - frame.height * (foot.y - 0.5))
        let sway = isStill ? 0 : 1.2 * GardenMotion.swing(time, period: 3.8, offset: Double(index) * 0.8)
        let isSelected = plant.id == selectedPlantID
        let isDimmed = selectedPlantID != nil && !isSelected
        let markerY = center.y - frame.height * 0.3
        return ZStack(alignment: .topLeading) {
            Button {
                onSelect(plant)
            } label: {
                ZStack {
                    if plant.id == newlyAddedPlantID {
                        PlantRippleHighlightView(
                            diameter: max(frame.width, frame.height) * 0.9,
                            onFinished: onClearNewlyAdded
                        )
                    }
                    Image(plant.artName)
                        .resizable()
                        .frame(width: frame.width, height: frame.height)
                        .rotationEffect(.degrees(sway), anchor: foot)
                        .scaleEffect(hasAppeared ? 1 : 0.2, anchor: foot)
                    IndoorPot(color: Color(gardenHex: spot.pot))
                        .frame(width: potSize.width, height: potSize.height)
                        .position(x: frame.width / 2, y: frame.height * foot.y + potSize.height * 0.28)
                }
                .frame(width: frame.width, height: frame.height)
                .contentShape(Rectangle().inset(by: frame.width * 0.22))
            }
            .buttonStyle(.plain)
            .position(center)
            .opacity(hasAppeared ? (isDimmed ? 0.45 : 1) : 0)
            .accessibilityLabel("\(plant.name), \(plant.health.title)")

            if isSelected {
                IndoorPlantTag(name: plant.name)
                    .position(x: tagX(center.x), y: markerY - size.height * 0.035)
                    .transition(.scale.combined(with: .opacity))
            } else {
                IndoorHealthDot(health: plant.health)
                    .position(x: center.x, y: markerY)
                    .opacity(hasAppeared && !isDimmed ? 1 : 0)
            }
        }
        .zIndex(isSelected ? 100 : 20 + Double(index))
    }

    /// Keep the tag pill on screen for spots near the edges.
    private func tagX(_ centerX: CGFloat) -> CGFloat {
        min(max(centerX, 70), size.width - 70)
    }
}

// MARK: - Scene pieces

/// Small health dot floating above each plant.
struct IndoorHealthDot: View {
    let health: PlantHealth

    var body: some View {
        Circle()
            .fill(health.tint)
            .frame(width: 11, height: 11)
            .padding(3)
            .background(Circle().fill(Color.white))
            .shadow(color: Color.black.opacity(0.12), radius: 3, y: 1)
            .accessibilityHidden(true)
    }
}

/// Dark green name pill shown over the selected plant.
struct IndoorPlantTag: View {
    let name: String

    var body: some View {
        HStack(spacing: 5) {
            Circle()
                .stroke(Color.white, lineWidth: 1.8)
                .frame(width: 10, height: 10)
            Text(name)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.white)
                .lineLimit(1)
        }
        .padding(.horizontal, 10)
        .frame(height: 28)
        .background(Capsule().fill(GardenPalette.forest))
        .overlay(Capsule().stroke(Color.white.opacity(0.35), lineWidth: 2).padding(-2))
        .shadow(color: GardenPalette.forest.opacity(0.35), radius: 6, y: 2)
        .accessibilityHidden(true)
    }
}

/// Simple flat pot with a rim, drawn under each indoor plant.
struct IndoorPot: View {
    let color: Color

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let height = proxy.size.height
            ZStack(alignment: .top) {
                Path { path in
                    path.move(to: CGPoint(x: width * 0.06, y: height * 0.18))
                    path.addLine(to: CGPoint(x: width * 0.94, y: height * 0.18))
                    path.addLine(to: CGPoint(x: width * 0.8, y: height))
                    path.addLine(to: CGPoint(x: width * 0.2, y: height))
                    path.closeSubpath()
                }
                .fill(color)
                Path { path in
                    path.move(to: CGPoint(x: width * 0.06, y: height * 0.3))
                    path.addLine(to: CGPoint(x: width * 0.94, y: height * 0.3))
                    path.addLine(to: CGPoint(x: width * 0.8, y: height))
                    path.addLine(to: CGPoint(x: width * 0.5, y: height))
                    path.closeSubpath()
                }
                .fill(Color.black.opacity(0.06))
                RoundedRectangle(cornerRadius: height * 0.08, style: .continuous)
                    .fill(color)
                    .brightness(-0.04)
                    .frame(width: width, height: height * 0.24)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Dashed pot-shaped "+" spot where a new plant can go.
struct IndoorEmptySpot: View {
    let size: CGSize

    var body: some View {
        let side = min(size.width, size.height)
        let shape = UnevenRoundedRectangle(
            topLeadingRadius: side * 0.12,
            bottomLeadingRadius: side * 0.38,
            bottomTrailingRadius: side * 0.38,
            topTrailingRadius: side * 0.12,
            style: .continuous
        )
        shape
            .fill(Color(gardenHex: 0xEFECD6).opacity(0.95))
            .overlay(
                shape.stroke(GardenPalette.forest.opacity(0.7), style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
            )
            .overlay(
                Image(systemName: "plus")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(GardenPalette.forest)
            )
            .frame(width: size.width, height: size.height)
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
        size: CGSize(width: 393, height: 852),
        plants: GardenPlant.samples.filter { !$0.isOutdoors && !$0.isInClinic },
        selectedPlantID: nil,
        onSelect: { _ in },
        onBackgroundTap: {}
    )
}
