import SwiftUI

// MARK: - Actions

/// What My Garden hands back to the app. Navigation lives outside this feature.
struct MyGardenActions {
    var addPlant: () -> Void = {}
    var suggestPlants: () -> Void = {}
    var openPlant: (GardenPlant) -> Void = { _ in }
    var performCare: (GardenPlant) -> Void = { _ in }
    var openDoctor: () -> Void = {}
    var openFertiliser: () -> Void = {}
    /// Illustrated gardener asset for the scene (male / female).
    var gardenerAsset: String = GardenerGender.female.artName
}

// MARK: - My Garden

/// The My Garden screen: the user's plants growing in the illustrated garden, or as a list.
///
/// Add it inside your tab bar. `bottomClearance` is the space kept free above the bottom
/// safe area for the tab bar, so cards and the legend sit just above it.
struct MyGardenView: View {
    /// Shared with `AppModel.garden` — must not be copied into `@State` or list/scene diverge.
    @Bindable var model: MyGardenViewModel
    private let actions: MyGardenActions
    private let bottomClearance: CGFloat
    init(
        model: MyGardenViewModel = MyGardenViewModel(),
        actions: MyGardenActions = MyGardenActions(),
        bottomClearance: CGFloat = 84
    ) {
        self.model = model
        self.actions = actions
        self.bottomClearance = bottomClearance
    }

    var body: some View {
        ZStack {
            sceneArea
            VStack(spacing: 0) {
                GardenHeaderView(model: model, onAddPlant: actions.addPlant)
                if model.viewMode == .list {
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
        .background(GardenPalette.canvas)
    }

    // MARK: - Scene

    private var sceneArea: some View {
        GeometryReader { proxy in
            let viewport = GardenViewport(size: proxy.size)
            ZStack(alignment: .topLeading) {
                GardenSkyBackdrop()
                GardenSceneView(
                    viewport: viewport,
                    plants: model.plants,
                    selection: GardenSceneSelection(
                        selectedPlantID: model.selectedPlantID,
                        onSelect: { select($0) },
                        onBackgroundTap: { handleBackgroundTap() }
                    ),
                    layers: GardenSceneLayers(decorPots: false, gardenerAsset: actions.gardenerAsset)
                )
                GardenTagLayer(viewport: viewport, model: model) { plant in
                    select(plant)
                }
                gardenHotspots(in: viewport)
            }
        }
        .ignoresSafeArea()
    }

    /// Tappable clinic shed and fertiliser station in the illustrated garden.
    private func gardenHotspots(in viewport: GardenViewport) -> some View {
        ZStack(alignment: .topLeading) {
            Button(action: actions.openDoctor) {
                Color.clear
                    .frame(width: 72, height: 72)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .position(viewport.screenPoint(ScenePoint(xUnits: 18, yUnits: 128)))
            .accessibilityLabel("Open plant doctor")

            Button(action: actions.openFertiliser) {
                Color.clear
                    .frame(width: 72, height: 72)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .position(viewport.screenPoint(ScenePoint(xUnits: 78, yUnits: 128)))
            .accessibilityLabel("Open fertiliser")
        }
        .frame(width: viewport.size.width, height: viewport.size.height, alignment: .topLeading)
    }

    // MARK: - Bottom panel

    private var bottomPanel: some View {
        VStack {
            Spacer()
            Group {
                if model.isEmpty {
                    GardenEmptyStateCard(onSuggest: actions.suggestPlants, onAdd: actions.addPlant)
                } else if let plant = model.selectedPlant {
                    GardenSelectionCard(
                        plant: plant,
                        onClose: { clearSelection() },
                        onView: {
                            clearSelection()
                            actions.openPlant(plant)
                        }
                    )
                    .id(plant.id)
                } else if model.showsLegend {
                    GardenLegendView()
                }
            }
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
        .padding(.horizontal, 16)
        .padding(.bottom, bottomClearance)
        .animation(.spring(response: 0.45, dampingFraction: 0.85), value: model.selectedPlantID)
        .animation(.spring(response: 0.45, dampingFraction: 0.85), value: model.viewMode)
        .animation(.spring(response: 0.45, dampingFraction: 0.85), value: model.isEmpty)
    }

    // MARK: - Intents

    private func select(_ plant: GardenPlant) {
        withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
            model.select(plant)
        }
    }

    private func handleBackgroundTap() {
        clearSelection()
    }

    private func clearSelection() {
        guard model.selectedPlantID != nil else {
            return
        }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
            model.clearSelection()
        }
    }
}

// MARK: - Previews
#Preview("My Garden") {
    MyGardenView()
}
