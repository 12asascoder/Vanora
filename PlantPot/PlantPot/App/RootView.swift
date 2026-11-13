import SwiftUI

// MARK: - Root

/// First launch shows onboarding; after that, the four tabs.
struct RootView: View {
    let app: AppModel

    @Environment(\.scenePhase) private var scenePhase
    @State private var firstTab: PlantPotMainTab = .home

    var body: some View {
        Group {
            if app.hasCompletedOnboarding {
                PlantPotTabView(app: app, initialTab: firstTab)
                    .transition(.opacity)
            } else {
                SetupFlowView(app: app, mode: .onboarding) { showGarden in
                    firstTab = showGarden ? .myGarden : .home
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: app.hasCompletedOnboarding)
        .environment(\.gardenAnimationsEnabled, app.preferences.gardenAnimations)
        .tint(GardenPalette.forest)
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .active:
                Task {
                    await app.refreshWeather()
                }
            case .background:
                app.save()
            default:
                return
            }
        }
    }
}

// MARK: - Tabs

/// Home, My Garden, Doctor and Fertiliser, sharing one app model.
struct PlantPotTabView: View {
    let app: AppModel

    @State private var selection: PlantPotMainTab
    @State private var homePath: [ProfileRoute] = []
    @State private var fertiliserPath: [FertiliserRoute] = []
    @State private var doctorRouter = AppRouter()
    @State private var setupMode: SetupMode?
    @State private var detailPlantID: String?
    @State private var tabBarCollapse: CGFloat = 0
    /// After tapping the compact pill, keep the full bar until scroll returns near the top.
    @State private var holdTabBarExpanded = false

    init(app: AppModel, initialTab: PlantPotMainTab = .home) {
        self.app = app
        _selection = State(initialValue: initialTab)
    }

    /// Tab bar only on root tab screens — never on Doctor camera / recovery pushes.
    private var showsTabBar: Bool {
        switch selection {
        case .home:
            return homePath.isEmpty
        case .fertiliser:
            return fertiliserPath.isEmpty
        case .doctor:
            return doctorRouter.doctorPath.isEmpty
        case .myGarden:
            return true
        }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch selection {
                case .home:
                    homeTab
                case .myGarden:
                    MyGardenView(model: app.garden, actions: gardenActions)
                case .fertiliser:
                    FertiliserFlowView(store: app.fertiliser, path: $fertiliserPath)
                case .doctor:
                    DoctorHostView(app: app, router: doctorRouter)
                }
            }
            .coordinateSpace(name: "plantPotTabBarScroll")
            .environment(\.plantPotTabBarScrollSpace, "plantPotTabBarScroll")
            .onPreferenceChange(PlantPotTabBarCollapseKey.self) { value in
                guard showsTabBar else {
                    return
                }
                if holdTabBarExpanded {
                    if value < 0.08 {
                        holdTabBarExpanded = false
                        tabBarCollapse = value
                    }
                    return
                }
                tabBarCollapse = value
            }

            if showsTabBar {
                PlantPotTabBar(
                    selection: $selection,
                    collapse: tabBarCollapse,
                    onExpandRequest: {
                        holdTabBarExpanded = true
                        tabBarCollapse = 0
                    }
                )
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: showsTabBar)
        .animation(.easeInOut(duration: 0.22), value: selection)
        .onChange(of: selection) { _, _ in
            tabBarCollapse = 0
            holdTabBarExpanded = false
            if selection != .doctor {
                doctorRouter.popDoctorToRoot()
            }
        }
        .onChange(of: showsTabBar) { _, visible in
            if visible == false {
                tabBarCollapse = 0
                holdTabBarExpanded = false
            }
        }
        .fullScreenCover(item: setupBinding) { item in
            SetupFlowView(app: app, mode: item.mode) { showGarden in
                setupMode = nil
                if showGarden {
                    selection = .myGarden
                }
            }
        }
        .sheet(item: detailBinding) { item in
            PlantDetailSheet(app: app, plantID: item.id)
        }
        .onChange(of: fertiliserPath) { _, _ in
            app.syncGarden()
        }
    }

    private var homeTab: some View {
        NavigationStack(path: $homePath) {
            HomeView(
                app: app,
                onAddPlant: { setupMode = .addPlant },
                onOpenProfile: { homePath.append(.profile) },
                onOpenGarden: { selection = .myGarden }
            )
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: ProfileRoute.self) { route in
                ProfileDestination(route: route, app: app, path: $homePath) { mode in
                    setupMode = mode
                }
            }
        }
    }

    private var gardenActions: MyGardenActions {
        MyGardenActions(
            addPlant: { setupMode = .addPlant },
            suggestPlants: { setupMode = .addPlant },
            openPlant: { plant in detailPlantID = plant.id },
            performCare: { plant in
                if plant.isInClinic || plant.health == .recovering {
                    doctorRouter.pendingClinicPlantID = plant.id
                    selection = .doctor
                } else {
                    app.water(plant.id)
                }
            },
            openDoctor: { selection = .doctor },
            openFertiliser: { selection = .fertiliser },
            gardenerAsset: app.profile.gardenerGender.artName
        )
    }

    // MARK: - Presentation bindings

    private var setupBinding: Binding<SetupItem?> {
        Binding(
            get: { setupMode.map(SetupItem.init) },
            set: { setupMode = $0?.mode }
        )
    }

    private var detailBinding: Binding<PlantIDItem?> {
        Binding(
            get: { detailPlantID.map(PlantIDItem.init) },
            set: { detailPlantID = $0?.id }
        )
    }
}

/// Wraps a setup mode so it can drive a full-screen cover.
struct SetupItem: Identifiable {
    let mode: SetupMode

    var id: String {
        switch mode {
        case .onboarding:
            return "onboarding"
        case .addPlant:
            return "add"
        case .placement(let catalogID):
            return "place-\(catalogID)"
        }
    }
}

/// Wraps a plant id so it can drive a sheet.
struct PlantIDItem: Identifiable {
    let id: String
}

// MARK: - Previews

#Preview("New user") {
    RootView(app: AppModel(storageURL: nil))
}

#Preview("Garden with plants") {
    RootView(app: .previewWithPlants())
}

extension AppModel {
    /// An in-memory model with the five design plants, for previews.
    static func previewWithPlants() -> AppModel {
        let app = AppModel(storageURL: nil)
        app.profile.name = "Riya"
        app.profile.city = "Chennai"
        app.garden.plants = GardenPlant.samples
        app.hasCompletedOnboarding = true
        app.syncGarden()
        return app
    }
}
