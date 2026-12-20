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
    /// Original artwork, or stations beside the cottage with beds that grow downwards.
    var arrangement: GardenArrangement = .classic
    /// Species-specific plant illustrations, the same ones Home and the plant details use.
    var speciesArt = true
}

// MARK: - Scene

/// The illustrated garden with all of its live motion.
///
/// Layer order follows the design: sky, trees, ground and beds, compost life, plants,
/// fence and flowers, then the gardener, clinic glow and sunbeam on top. `extras` draws
/// on top in scene space and receives the animation clock.
///
/// With the `.expandable` arrangement the scene is `viewport.extraRows` pairs of beds taller:
/// full-scene layers (sky, trees, sun) keep the original 100 × 150 size and the cut-out pieces
/// below the beds move down.
struct GardenSceneView<Extras: View>: View {
    let viewport: GardenViewport
    let plants: [GardenPlant]
    let selection: GardenSceneSelection
    let layers: GardenSceneLayers
    /// Outdoor sky / rain / storm treatment from live weather.
    var weather: GardenWeatherMood = .sunny
    /// Night look: deep blue tint, moon and stars instead of the sun.
    var isNight = false
    var newlyAddedPlantID: GardenPlant.ID?
    var onClearNewlyAdded: () -> Void = {}
    /// Drawn on top in scene space. Receives the viewport the scene is drawn in and the clock.
    let extras: (GardenViewport, Double) -> Extras

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.gardenAnimationsEnabled) private var animationsEnabled
    @Environment(\.gardenSceneActive) private var sceneActive
    @State private var hasAppeared = false
    @State private var isOnScreen = false

    init(
        viewport: GardenViewport,
        plants: [GardenPlant] = [],
        selection: GardenSceneSelection = .none,
        layers: GardenSceneLayers = GardenSceneLayers(),
        weather: GardenWeatherMood = .sunny,
        isNight: Bool = false,
        newlyAddedPlantID: GardenPlant.ID? = nil,
        onClearNewlyAdded: @escaping () -> Void = {},
        @ViewBuilder extras: @escaping (GardenViewport, Double) -> Extras
    ) {
        self.viewport = viewport
        self.plants = plants
        self.selection = selection
        self.layers = layers
        self.weather = weather
        self.isNight = isNight
        self.newlyAddedPlantID = newlyAddedPlantID
        self.onClearNewlyAdded = onClearNewlyAdded
        self.extras = extras
    }

    private var isStill: Bool { reduceMotion || !animationsEnabled || !sceneActive || !isOnScreen }

    var body: some View {
        let drawn = viewport.drawing
        let size = drawn.worldSize
        let baseSize = drawn.baseWorldSize
        let stations = GardenStations.of(layers.arrangement)
        ZStack(alignment: .topLeading) {
            if isOnScreen {
                // Static art stays off the display clock so PDF layers are not redrawn every frame.
                // Animated bands sit between them so depth order matches the illustration.
                ZStack(alignment: .topLeading) {
                    backLayer(in: drawn)
                    if isNight {
                        // The painted sky is pale; cover it so the whole sky reads as night.
                        LinearGradient(
                            colors: [GardenTimeOfDay.nightSky, GardenTimeOfDay.nightSky.opacity(0)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(width: size.width, height: baseSize.height * 0.42)
                        .allowsHitTesting(false)
                    }

                    TimelineView(GardenAnim.sceneClock(paused: isStill)) { timeline in
                        let time = GardenAnim.sceneTime(from: timeline.date, paused: isStill)
                        ZStack(alignment: .topLeading) {
                            GardenSkyLife(size: baseSize, time: time, weather: weather, isNight: isNight)
                            GardenTreesLayer(size: baseSize, time: time)
                        }
                    }

                    midLayer(in: drawn)
                    if layers.decorPots {
                        GardenArtLayer(name: "garden-potted", size: baseSize)
                    }

                    TimelineView(GardenAnim.sceneClock(paused: isStill)) { timeline in
                        let time = GardenAnim.sceneTime(from: timeline.date, paused: isStill)
                        ZStack(alignment: .topLeading) {
                            GardenStationLife(viewport: drawn, time: time, stations: stations)
                            plantLayer(in: drawn, time: time)
                        }
                    }

                    frontLayer(in: drawn)

                    TimelineView(GardenAnim.sceneClock(paused: isStill)) { timeline in
                        let time = GardenAnim.sceneTime(from: timeline.date, paused: isStill)
                        ZStack(alignment: .topLeading) {
                            GardenFlowersView(viewport: drawn, time: time, flowers: flowerSpecs(for: drawn))
                            if layers.gardener {
                                GardenGardenerView(
                                    viewport: drawn, time: time, asset: layers.gardenerAsset
                                )
                            }
                            GardenClinicLife(
                                viewport: drawn,
                                time: time,
                                hasPatient: plants.contains { $0.isInClinic },
                                stations: stations
                            )
                            if !isNight {
                                GardenSunBeam(size: baseSize, time: time, weather: weather)
                            }
                            GardenWeatherAtmosphere(size: size, mood: weather, time: time)
                                .drawingGroup(opaque: false, colorMode: .linear)
                            extras(drawn, time)
                        }
                    }
                }
                .frame(width: size.width, height: size.height, alignment: .topLeading)
                .colorMultiply(artTint)
                .animation(GardenAnim.weather, value: weather)
                .animation(.easeInOut(duration: 1.2), value: isNight)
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
            // Defer grow-in one beat so the first frame paints before springs run.
            Task { @MainActor in
                hasAppeared = true
            }
        }
        .onDisappear { isOnScreen = false }
        .accessibilityHidden(true)
    }

    private var artTint: Color {
        if isNight {
            return GardenTimeOfDay.nightTint(for: weather)
        }
        switch weather {
        case .sunny: return .white
        case .cloudy: return Color(gardenHex: 0xD8DEE6)
        case .rainy: return Color(gardenHex: 0xC2CDD8)
        case .stormy: return Color(gardenHex: 0xA8B0BC)
        }
    }

    // MARK: Art layers

    @ViewBuilder
    private func backLayer(in drawn: GardenViewport) -> some View {
        if layers.arrangement == .expandable {
            GardenExpandableBack(size: drawn.worldSize, baseSize: drawn.baseWorldSize)
        } else {
            GardenArtLayer(name: "garden-back", size: drawn.worldSize)
        }
    }

    @ViewBuilder
    private func midLayer(in drawn: GardenViewport) -> some View {
        if layers.arrangement == .expandable {
            GardenExpandableMid(viewport: drawn)
        } else {
            GardenArtLayer(name: "garden-mid", size: drawn.worldSize)
        }
    }

    @ViewBuilder
    private func frontLayer(in drawn: GardenViewport) -> some View {
        if layers.arrangement == .expandable {
            GardenExpandableFront(viewport: drawn)
        } else {
            GardenArtLayer(name: "garden-front", size: drawn.worldSize)
        }
    }

    private func flowerSpecs(for drawn: GardenViewport) -> [GardenFlowerSpec] {
        GardenFlowersView.flowers(for: layers.arrangement, extraRows: drawn.extraRows)
    }

    private func plantLayer(in drawn: GardenViewport, time: Double) -> some View {
        ForEach(Array(plants.enumerated()), id: \.element.id) { index, plant in
            GardenPlantSprite(
                plant: plant,
                viewport: drawn,
                time: time,
                order: index,
                isSelected: plant.id == selection.selectedPlantID,
                hasAppeared: hasAppeared,
                isNewlyAdded: plant.id == newlyAddedPlantID,
                usesSpeciesArt: layers.speciesArt,
                onRippleFinished: onClearNewlyAdded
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
        layers: GardenSceneLayers = GardenSceneLayers(),
        weather: GardenWeatherMood = .sunny,
        isNight: Bool = false,
        newlyAddedPlantID: GardenPlant.ID? = nil,
        onClearNewlyAdded: @escaping () -> Void = {}
    ) {
        self.init(
            viewport: viewport,
            plants: plants,
            selection: selection,
            layers: layers,
            weather: weather,
            isNight: isNight,
            newlyAddedPlantID: newlyAddedPlantID,
            onClearNewlyAdded: onClearNewlyAdded
        ) { _, _ in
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
    var weather: GardenWeatherMood = .sunny
    var isNight = false

    var body: some View {
        let colors = isNight
            ? (top: GardenTimeOfDay.nightSky, bottom: Color(gardenHex: 0x2F4A3A))
            : Self.colors(for: weather)
        LinearGradient(
            gradient: Gradient(stops: [
                Gradient.Stop(color: colors.top, location: 0.5),
                Gradient.Stop(color: colors.bottom, location: 0.5)
            ]),
            startPoint: .top,
            endPoint: .bottom
        )
        .animation(GardenAnim.weather, value: weather)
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
