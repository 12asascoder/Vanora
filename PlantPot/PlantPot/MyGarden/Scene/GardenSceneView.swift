import SwiftUI

// MARK: - Selection

/// Which plant is highlighted and what taps do.
struct GardenSceneSelection {
    var selectedPlantID: GardenPlant.ID?
    var onSelect: (GardenPlant) -> Void = { _ in }
    var onBackgroundTap: () -> Void = {}

    /// For scenes that only decorate a screen.
    static var none: GardenSceneSelection { GardenSceneSelection() }
}

// MARK: - Optional layers

/// Parts of the scene a screen can leave out.
struct GardenSceneLayers {
    /// The decorative pots by the cottage. Hidden in My Garden so only the user's plants show.
    var decorPots = true
    /// The gardener by the beds. Turn off when `extras` places the gardener somewhere else.
    var gardener = true
    /// Illustrated gardener asset (`garden-gardener` or `garden-gardener-female`).
    var gardenerAsset = GardenerGender.female.artName
}

// MARK: - Scene

/// The illustrated garden with all of its live motion.
///
/// Layer order follows the design: sky, trees, ground and beds, compost life, plants,
/// fence and flowers, then the gardener, clinic glow and sunbeam on top. `extras` draws
/// on top in scene space and receives the animation clock.
struct GardenSceneView<Extras: View>: View {
    let viewport: GardenViewport
    let plants: [GardenPlant]
    let selection: GardenSceneSelection
    let layers: GardenSceneLayers
    /// Drawn on top in scene space. Receives the viewport the scene is drawn in and the clock.
    let extras: (GardenViewport, Double) -> Extras

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.gardenAnimationsEnabled) private var animationsEnabled
    @State private var hasAppeared = false
    @State private var isOnScreen = false

    init(
        viewport: GardenViewport,
        plants: [GardenPlant] = [],
        selection: GardenSceneSelection = .none,
        layers: GardenSceneLayers = GardenSceneLayers(),
        @ViewBuilder extras: @escaping (GardenViewport, Double) -> Extras
    ) {
        self.viewport = viewport
        self.plants = plants
        self.selection = selection
        self.layers = layers
        self.extras = extras
    }

    private var isStill: Bool { reduceMotion || !animationsEnabled }

    var body: some View {
        let drawn = viewport.drawing
        ZStack(alignment: .topLeading) {
            if isOnScreen {
                TimelineView(.animation(minimumInterval: 1 / 30, paused: isStill)) { timeline in
                    let seconds = timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 86_400)
                    world(in: drawn, time: isStill ? 0 : seconds)
                }
                .frame(width: drawn.worldSize.width, height: drawn.worldSize.height, alignment: .topLeading)
                .environment(\.gardenPinScale, 1 / drawn.magnification)
                .scaleEffect(drawn.magnification, anchor: .topLeading)
                .offset(x: viewport.worldOrigin.x, y: viewport.worldOrigin.y)
            }
        }
        .frame(width: viewport.size.width, height: viewport.size.height, alignment: .topLeading)
        .clipped()
        .contentShape(Rectangle())
        .onTapGesture(perform: selection.onBackgroundTap)
        .onAppear {
            isOnScreen = true
            Task { @MainActor in
                hasAppeared = true
            }
        }
        .onDisappear { isOnScreen = false }
        .accessibilityHidden(true)
    }

    /// The whole garden, drawn at the capped size. Only moving parts change from frame to frame.
    private func world(in drawn: GardenViewport, time: Double) -> some View {
        let size = drawn.worldSize
        return ZStack(alignment: .topLeading) {
            Group {
                GardenArtLayer(name: "garden-back", size: size)
                GardenSkyLife(size: size, time: time)
                GardenTreesLayer(size: size, time: time)
                GardenArtLayer(name: "garden-mid", size: size)
                GardenStationLife(viewport: drawn, time: time)
                if layers.decorPots {
                    GardenArtLayer(name: "garden-potted", size: size)
                }
            }
            Group {
                plantLayer(in: drawn, time: time)
                GardenArtLayer(name: "garden-front", size: size)
                GardenFlowersView(viewport: drawn, time: time)
                if layers.gardener {
                    GardenGardenerView(viewport: drawn, time: time, asset: layers.gardenerAsset)
                }
                GardenClinicLife(viewport: drawn, time: time, hasPatient: plants.contains { $0.isInClinic })
                GardenSunBeam(size: size, time: time)
                extras(drawn, time)
            }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
    }

    private func plantLayer(in drawn: GardenViewport, time: Double) -> some View {
        ForEach(Array(plants.enumerated()), id: \.element.id) { index, plant in
            GardenPlantSprite(
                plant: plant,
                viewport: drawn,
                time: time,
                order: index,
                isSelected: plant.id == selection.selectedPlantID,
                hasAppeared: hasAppeared
            ) {
                selection.onSelect(plant)
            }
        }
    }
}

extension GardenSceneView where Extras == EmptyView {
    init(
        viewport: GardenViewport,
        plants: [GardenPlant] = [],
        selection: GardenSceneSelection = .none,
        layers: GardenSceneLayers = GardenSceneLayers()
    ) {
        self.init(viewport: viewport, plants: plants, selection: selection, layers: layers) { _, _ in
            EmptyView()
        }
    }
}

// MARK: - Animation setting

private struct GardenAnimationsKey: EnvironmentKey {
    static let defaultValue = true
}

private struct GardenPinScaleKey: EnvironmentKey {
    static let defaultValue: CGFloat = 1
}

extension EnvironmentValues {
    /// The "Garden animations" preference. When off, every scene holds still.
    var gardenAnimationsEnabled: Bool {
        get { self[GardenAnimationsKey.self] }
        set { self[GardenAnimationsKey.self] = newValue }
    }

    /// Undoes the scene's zoom for tags and badges pinned inside it, so they keep their size.
    var gardenPinScale: CGFloat {
        get { self[GardenPinScaleKey.self] }
        set { self[GardenPinScaleKey.self] = newValue }
    }
}

// MARK: - Backdrop

/// Fills the screen beyond the illustration: sky above, grass below.
struct GardenSkyBackdrop: View {
    var body: some View {
        LinearGradient(
            gradient: Gradient(stops: [
                Gradient.Stop(color: GardenPalette.skyTop, location: 0.5),
                Gradient.Stop(color: GardenPalette.grass, location: 0.5)
            ]),
            startPoint: .top,
            endPoint: .bottom
        )
    }
}

// MARK: - Art layers

/// A full-scene vector layer from `MyGardenArt.xcassets`.
struct GardenArtLayer: View {
    let name: String
    let size: CGSize

    var body: some View {
        Image(name)
            .resizable()
            .frame(width: size.width, height: size.height)
            .allowsHitTesting(false)
    }
}

/// One swaying tree, pivoting at the base of its trunk.
struct GardenTreeSpec: Identifiable, Sendable {
    let asset: String
    let pivot: UnitPoint
    let period: Double
    let offset: Double

    var id: String { asset }
}

/// The four trees, each swaying on its own rhythm.
struct GardenTreesLayer: View {
    let size: CGSize
    let time: Double

    private static let trees = [
        GardenTreeSpec(asset: "garden-tree1", pivot: UnitPoint(x: 0.06, y: 0.3467), period: 5.2, offset: 0),
        GardenTreeSpec(asset: "garden-tree2", pivot: UnitPoint(x: 0.66, y: 0.3067), period: 6.1, offset: 2),
        GardenTreeSpec(asset: "garden-tree3", pivot: UnitPoint(x: 0.84, y: 0.3133), period: 5.6, offset: 1),
        GardenTreeSpec(asset: "garden-tree4", pivot: UnitPoint(x: 0.95, y: 0.42), period: 6.6, offset: 3)
    ]

    var body: some View {
        ZStack(alignment: .topLeading) {
            ForEach(Self.trees) { tree in
                Image(tree.asset)
                    .resizable()
                    .frame(width: size.width, height: size.height)
                    .rotationEffect(
                        .degrees(0.8 * GardenMotion.swing(time, period: tree.period, offset: tree.offset)),
                        anchor: tree.pivot
                    )
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Sky

/// A drifting cloud: share of scene width, height from the top, and loop length.
struct GardenCloudSpec: Identifiable, Sendable {
    let widthShare: CGFloat
    let topShare: CGFloat
    let period: Double
    let offset: Double

    var id: Double { period }
}

/// Glowing sun and slow clouds.
struct GardenSkyLife: View {
    let size: CGSize
    let time: Double

    private static let clouds = [
        GardenCloudSpec(widthShare: 0.22, topShare: 0.04, period: 120, offset: 0),
        GardenCloudSpec(widthShare: 0.16, topShare: 0.10, period: 180, offset: 70),
        GardenCloudSpec(widthShare: 0.13, topShare: 0.02, period: 240, offset: 180)
    ]

    var body: some View {
        ZStack(alignment: .topLeading) {
            sunGlow
            ForEach(Self.clouds) { cloud in
                cloudView(cloud)
            }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .allowsHitTesting(false)
    }

    private var sunGlow: some View {
        let diameter = size.width * 0.3
        let amount = GardenMotion.breathe(time, period: 6)
        let glow = Gradient(stops: [
            Gradient.Stop(color: Color.white.opacity(0.9), location: 0),
            Gradient.Stop(color: GardenPalette.sunlight, location: 0.4),
            Gradient.Stop(color: GardenPalette.sunlight.opacity(0), location: 0.7)
        ])
        return Circle()
            .fill(RadialGradient(gradient: glow, center: .center, startRadius: 0, endRadius: diameter * 0.707))
            .frame(width: diameter, height: diameter)
            .scaleEffect(0.92 + 0.18 * amount)
            .opacity(0.8 + 0.2 * amount)
            .position(x: size.width * 0.69 + diameter / 2, y: diameter / 2 - size.height * 0.04)
    }

    private func cloudView(_ cloud: GardenCloudSpec) -> some View {
        let width = size.width * cloud.widthShare
        let height = width * 120 / 216
        let progress = GardenMotion.cycle(time, period: cloud.period, offset: cloud.offset)
        let left = size.width * (-0.3 + 1.4 * progress)
        return Image("garden-cloud")
            .resizable()
            .frame(width: width, height: height)
            .position(x: left + width / 2, y: size.height * cloud.topShare + height / 2)
    }
}

/// Soft warm light falling across the garden.
struct GardenSunBeam: View {
    let size: CGSize
    let time: Double

    var body: some View {
        let light = Gradient(stops: [
            Gradient.Stop(color: GardenPalette.sunlight.opacity(0.3), location: 0),
            Gradient.Stop(color: GardenPalette.sunlight.opacity(0), location: 0.8)
        ])
        GardenBeamShape()
            .fill(LinearGradient(gradient: light, startPoint: .top, endPoint: .bottom))
            .frame(width: size.width, height: size.height)
            .opacity(0.55 + 0.45 * GardenMotion.breathe(time, period: 6))
            .allowsHitTesting(false)
    }
}

/// The wedge of light from the sun, in shares of the scene size.
struct GardenBeamShape: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + rect.width * 0.84, y: rect.minY + rect.height * 0.04))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.053))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.58, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.10, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

// MARK: - Previews
#Preview("Garden scene") {
    GeometryReader { proxy in
        let viewport = GardenViewport(size: proxy.size)
        ZStack {
            GardenSkyBackdrop()
            GardenSceneView(viewport: viewport, plants: GardenPlant.samples)
        }
    }
    .frame(width: 390, height: 844)
    .ignoresSafeArea()
}
