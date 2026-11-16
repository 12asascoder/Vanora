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
        .dismissKeyboardInteractively()
        .plantPotDismissKeyboardGlobally()
        .environment(\.gardenAnimationsEnabled, app.preferences.gardenAnimations)
        .environment(\.gardenSceneActive, scenePhase == .active)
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

/// Home, My Garden, Doctor and Fertiliser via SwiftUI's native `TabView`.
struct PlantPotTabView: View {
    let app: AppModel

    @State private var selection: PlantPotMainTab
    @State private var homePath: [ProfileRoute] = []
    @State private var fertiliserPath: [FertiliserRoute] = []
    @State private var doctorRouter = AppRouter()
    @State private var setupMode: SetupMode?
    @State private var detailPlantID: String?

    init(app: AppModel, initialTab: PlantPotMainTab = .home) {
        self.app = app
        _selection = State(initialValue: initialTab)
    }

    var body: some View {
        TabView(selection: $selection) {
            Tab(
                PlantPotMainTab.home.title,
                systemImage: PlantPotMainTab.home.systemImage,
                value: PlantPotMainTab.home
            ) {
                homeTab
            }

            Tab(
                PlantPotMainTab.myGarden.title,
                systemImage: PlantPotMainTab.myGarden.systemImage,
                value: PlantPotMainTab.myGarden
            ) {
                MyGardenView(
                    model: app.garden,
                    actions: gardenActions,
                    bottomClearance: 16,
                    weather: app.weather
                )
            }

            Tab(
                PlantPotMainTab.doctor.title,
                systemImage: PlantPotMainTab.doctor.systemImage,
                value: PlantPotMainTab.doctor
            ) {
                DoctorHostView(app: app, router: doctorRouter)
            }

            Tab(
                PlantPotMainTab.fertiliser.title,
                systemImage: PlantPotMainTab.fertiliser.systemImage,
                value: PlantPotMainTab.fertiliser
            ) {
                FertiliserFlowView(store: app.fertiliser, path: $fertiliserPath)
            }
        }
        .tint(GardenPalette.forest)
        .onChange(of: selection) { _, newValue in
            if newValue != .doctor {
                doctorRouter.popDoctorToRoot()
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
                .presentationBackground(.ultraThinMaterial)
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
                onOpenGarden: { selection = .myGarden },
                onOpenPlant: { plant in
                    app.garden.select(plant)
                    selection = .myGarden
                    detailPlantID = plant.id
                }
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
            refreshWeather: {
                Task(priority: .utility) { await app.refreshWeather(force: false) }
            },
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
