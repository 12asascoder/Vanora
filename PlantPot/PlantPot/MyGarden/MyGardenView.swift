import SwiftUI

// MARK: - Actions

/// What My Garden hands back to the app. Navigation lives outside this feature.
struct MyGardenActions {
    var addPlant: () -> Void = {}
    var suggestPlants: () -> Void = {}
    var openPlant: (GardenPlant) -> Void = { _ in }
    var openDoctor: () -> Void = {}
    var openFertiliser: () -> Void = {}
    /// Refresh local weather so the outdoor atmosphere stays in sync.
    var refreshWeather: () -> Void = {}
    /// Illustrated gardener asset for the scene (male / female).
    var gardenerAsset: String = GardenerGender.female.artName
}

// MARK: - My Garden

/// The My Garden screen: the user's plants growing in the illustrated garden, or as a list.
///
/// Outdoor weather drives sky / rain / storm atmosphere. Tapping the cottage steps inside
/// to an indoor living-room scene for plants kept indoors. When the outdoor beds fill up,
/// two more beds are added below and the garden scrolls vertically.
struct MyGardenView: View {
    /// Shared with `AppModel.garden` — must not be copied into `@State` or list/scene diverge.
    @Bindable var model: MyGardenViewModel
    private let actions: MyGardenActions
    private let bottomClearance: CGFloat
    private let weather: WeatherSnapshot?
    private let usesCelsius: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var space: GardenSpace = .outdoor
    @State private var isNight = GardenTimeOfDay.isNight()
    @State private var enterTask: Task<Void, Never>?
    @State private var scrollPosition = ScrollPosition(edge: .top)

    init(
        model: MyGardenViewModel = MyGardenViewModel(),
        actions: MyGardenActions = MyGardenActions(),
        bottomClearance: CGFloat = 84,
        weather: WeatherSnapshot? = nil,
        usesCelsius: Bool = true
    ) {
        self.model = model
        self.actions = actions
        self.bottomClearance = bottomClearance
        self.weather = weather
        self.usesCelsius = usesCelsius
    }

    private var mood: GardenWeatherMood {
        weather?.gardenMood ?? .sunny
    }

    private var outdoorPlants: [GardenPlant] {
        model.listedPlants.filter { $0.isOutdoors || $0.isInClinic }
    }

    private var indoorPlants: [GardenPlant] {
        model.listedPlants.filter { !$0.isOutdoors && !$0.isInClinic }
    }

    /// Pairs of beds added below the original four (from all plants, so filters never shrink the garden).
    private var extraRows: Int {
        GardenSlots.extraRows(for: model.plants)
    }

    private var showsOutdoorChrome: Bool {
        space == .outdoor
    }

    var body: some View {
        ZStack {
            sceneArea
            if space == .steppingInside {
                GardenSteppingInsideOverlay(isNight: isNight)
                    .transition(.opacity)
            }
            VStack(spacing: 0) {
                header
                if model.viewMode == .list, space == .outdoor {
                    GardenPlantListView(model: model, bottomClearance: bottomClearance) { plant in
                        select(plant)
                    }
                    .ignoresSafeArea(edges: .bottom)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                } else {
                    Spacer(minLength: 0)
                }
            }
            bottomPanel
        }
        .background(isNight ? GardenTimeOfDay.nightSky : GardenPalette.canvas)
        .animation(GardenAnim.door, value: space)
        .animation(GardenAnim.weather, value: mood)
        .sensoryFeedback(.selection, trigger: model.selectedPlantID)
        .sensoryFeedback(.impact(flexibility: .soft, intensity: 0.55), trigger: space)
        .onAppear {
            // Soft refresh — never blocks first paint; only hits network if cache is stale.
            actions.refreshWeather()
            if model.hasNewlyAddedIndoorPlant {
                space = .indoor
            }
        }
        .onDisappear {
            enterTask?.cancel()
            model.clearNewlyAdded()
        }
        .task {
            // Re-check once a minute so the garden turns to night (and back) on its own.
            while !Task.isCancelled {
                isNight = GardenTimeOfDay.isNight()
                try? await Task.sleep(for: .seconds(60))
            }
        }
    }

    // MARK: - Header

    @ViewBuilder
    private var header: some View {
        if space == .indoor {
            VStack(spacing: 0) {
                IndoorGardenHeader(
                    plantCount: indoorPlants.count,
                    hint: indoorHint,
                    isNight: isNight,
                    onBack: { exitHouse() }
                )
                if let selected = selectedIndoor, selected.spot.cardOnTop {
                    indoorCard(selected.plant, spot: selected.spot)
                        .padding(.horizontal, 16)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .transition(.move(edge: .top).combined(with: .opacity))
        } else if showsOutdoorChrome {
            GardenHeaderView(
                model: model,
                weather: weather,
                usesCelsius: usesCelsius,
                isNight: isNight,
                onAddPlant: actions.addPlant
            )
            .transition(.move(edge: .top).combined(with: .opacity))
        }
    }

    // MARK: - Scene

    private var sceneArea: some View {
        GeometryReader { proxy in
            ZStack {
                if space == .indoor {
                    GardenIndoorScene(
                        size: proxy.size,
                        plants: indoorPlants,
                        selectedPlantID: model.selectedPlantID,
                        weather: mood,
                        isNight: isNight,
                        newlyAddedPlantID: model.newlyAddedPlantID,
                        onClearNewlyAdded: { model.clearNewlyAdded() },
                        onAddPlant: actions.addPlant,
                        onSelect: { select($0) },
                        onBackgroundTap: { clearSelection() }
                    )
                    .transition(
                        .asymmetric(
                            insertion: .scale(scale: 1.08).combined(with: .opacity),
                            removal: .opacity
                        )
                    )
                } else {
                    outdoorScene(size: proxy.size)
                        .scaleEffect(
                            space == .steppingInside ? 1.55 : 1,
                            anchor: UnitPoint(x: 0.2, y: 0.28)
                        )
                        .blur(radius: space == .steppingInside && !reduceMotion ? 6 : 0)
                        .opacity(space == .steppingInside ? 0.35 : 1)
                        .transaction { transaction in
                            transaction.animation = GardenAnim.door
                        }
                        .transition(.opacity)
                }
            }
        }
        .ignoresSafeArea()
    }

    private func outdoorScene(size: CGSize) -> some View {
        GardenScrollContainer(
            size: size,
            extraRows: extraRows,
            revealedPlant: model.newlyAddedPlantID.flatMap { id in outdoorPlants.first { $0.id == id } },
            position: $scrollPosition
        ) { viewport in
            outdoorContent(viewport: viewport)
        }
        .background(GardenSkyBackdrop(weather: mood, isNight: isNight))
    }

    private func outdoorContent(viewport: GardenViewport) -> some View {
        ZStack(alignment: .topLeading) {
            GardenSkyBackdrop(weather: mood, isNight: isNight)
            GardenSceneView(
                viewport: viewport,
                plants: outdoorPlants,
                selection: GardenSceneSelection(
                    selectedPlantID: model.selectedPlantID,
                    onSelect: { select($0) },
                    onBackgroundTap: { clearSelection() }
                ),
                layers: GardenSceneLayers(
                    decorPots: false,
                    gardenerAsset: actions.gardenerAsset,
                    arrangement: .expandable, speciesArt: true
                ),
                weather: mood,
                isNight: isNight,
                newlyAddedPlantID: model.newlyAddedPlantID,
                onClearNewlyAdded: { model.clearNewlyAdded() }
            )
            GardenTagLayer(viewport: viewport, model: model, plants: outdoorPlants) { plant in
                select(plant)
            }
            GardenHotspotsView(
                viewport: viewport,
                onEnterHouse: enterHouse,
                onOpenDoctor: actions.openDoctor,
                onOpenFertiliser: actions.openFertiliser
            )
        }
    }

    // MARK: - Bottom panel

    private var bottomPanel: some View {
        VStack {
            Spacer()
            Group {
                if space == .indoor {
                    indoorBottomChrome
                } else if space == .steppingInside {
                    EmptyView()
                } else if model.isEmpty {
                    GardenEmptyStateCard(onSuggest: actions.suggestPlants, onAdd: actions.addPlant)
                } else if let plant = model.selectedPlant {
                    selectionCard(for: plant)
                } else if model.showsLegend, space == .outdoor {
                    GardenLegendView()
                }
            }
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
        .padding(.horizontal, 16)
        .padding(.bottom, bottomClearance)
        .animation(GardenAnim.snappy, value: model.selectedPlantID)
        .animation(GardenAnim.soft, value: model.viewMode)
        .animation(GardenAnim.soft, value: model.isEmpty)
        .animation(GardenAnim.door, value: space)
    }

    private func selectionCard(for plant: GardenPlant) -> some View {
        GardenSelectionCard(
            plant: plant,
            onClose: { clearSelection() },
            onView: {
                clearSelection()
                actions.openPlant(plant)
            }
        )
        .id(plant.id)
    }
}

// MARK: - Indoor chrome

extension MyGardenView {
    /// The selected indoor plant and the spot it sits on.
    private var selectedIndoor: (plant: GardenPlant, spot: IndoorSpot)? {
        guard let id = model.selectedPlantID,
              let index = indoorPlants.firstIndex(where: { $0.id == id }) else {
            return nil
        }
        return (indoorPlants[index], IndoorLayout.spot(for: index))
    }

    private var indoorHint: String? {
        if selectedIndoor != nil {
            return nil
        }
        return indoorPlants.isEmpty
            ? "No plants yet · tap a + spot to place one"
            : "Tap a plant to see how it’s doing"
    }

    @ViewBuilder
    private var indoorBottomChrome: some View {
        if let selected = selectedIndoor {
            if !selected.spot.cardOnTop {
                indoorCard(selected.plant, spot: selected.spot)
            }
        }
    }

    private func indoorCard(_ plant: GardenPlant, spot: IndoorSpot) -> some View {
        IndoorPlantCard(
            plant: plant,
            spotLabel: spot.label,
            onClose: { clearSelection() },
            onView: {
                clearSelection()
                actions.openPlant(plant)
            }
        )
        .id(plant.id)
    }
}

// MARK: - Intents

extension MyGardenView {
    private func select(_ plant: GardenPlant) {
        withAnimation(GardenAnim.snappy) {
            model.select(plant)
        }
    }

    private func clearSelection() {
        guard model.selectedPlantID != nil else {
            return
        }
        withAnimation(GardenAnim.snappy) {
            model.clearSelection()
        }
    }

    private func enterHouse() {
        guard space == .outdoor else {
            return
        }
        clearSelection()
        // The step-inside zoom is aimed at the cottage, which is at the top of the garden.
        scrollPosition.scrollTo(edge: .top)
        if model.viewMode == .list {
            withAnimation(GardenAnim.snappy) {
                model.show(.garden)
            }
        }
        enterTask?.cancel()
        withAnimation(reduceMotion ? .easeOut(duration: 0.15) : GardenAnim.door) {
            space = .steppingInside
        }
        enterTask = Task { @MainActor in
            let delay: Duration = reduceMotion ? .milliseconds(120) : .milliseconds(520)
            try? await Task.sleep(for: delay)
            guard !Task.isCancelled else {
                return
            }
            withAnimation(reduceMotion ? .easeOut(duration: 0.18) : GardenAnim.lush) {
                space = .indoor
            }
        }
    }

    private func exitHouse() {
        enterTask?.cancel()
        clearSelection()
        withAnimation(reduceMotion ? .easeOut(duration: 0.15) : GardenAnim.door) {
            space = .outdoor
        }
    }
}

// MARK: - Previews
#Preview("My Garden") {
    MyGardenView(
        weather: WeatherSnapshot(
            temperature: 31,
            sunHours: 8,
            rainTomorrow: false,
            stormTonight: false,
            weatherCode: 0
        )
    )
}
#Preview("My Garden · storm") {
    MyGardenView(
        weather: WeatherSnapshot(
            temperature: 24,
            sunHours: 1,
            rainTomorrow: true,
            stormTonight: true,
            weatherCode: 95
        )
    )
}
