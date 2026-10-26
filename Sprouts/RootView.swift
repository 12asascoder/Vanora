import SwiftUI

enum AppTab: Hashable {
    case home
    case garden
    case doctor
    case fertiliser
}

struct RootView: View {
    @Bindable var auth: AuthSessionModel
    @Bindable var doctor: DoctorModel
    @State private var tab = AppTab.home
    @State private var homePath: [GardenRoute] = []
    @State private var gardenPath: [GardenRoute] = []
    @State private var showAdd = false
    @State private var homePath: [GardenRoute] = []
    @State private var gardenPath: [GardenRoute] = []

    var body: some View {
<<<<<<< Updated upstream
        tabView
            .tint(Theme.gardenPrimary)
            .background {
                TabBarBottomOffset(amount: 8)
            }
            .background(Theme.gardenCanvas.ignoresSafeArea())
            .onChange(of: tab) { _, _ in
                Haptics.tap()
            }
            .sheet(isPresented: $showAdd) {
                addSheet
            }
    }

    private var tabView: some View {
        TabView(selection: $tab) {
            Tab("Home", systemImage: "house.fill", value: AppTab.home) {
                homeContent
            }
            Tab("Garden", systemImage: "leaf.fill", value: AppTab.garden) {
                gardenContent
            }
            Tab("Doctor", systemImage: "stethoscope", value: AppTab.doctor) {
                doctorContent
            }
            Tab("Fertiliser", systemImage: "drop.fill", value: AppTab.fertiliser) {
                fertiliserContent
            }
        }
    }

    private var homeContent: some View {
        HomeStackView(path: $homePath, displayName: auth.displayName, onAdd: addPlant)
            .toolbarVisibility(barVisibility(homePath.isEmpty), for: .tabBar)
    }

    private var gardenContent: some View {
        GardenStackView(path: $gardenPath)
            .toolbarVisibility(barVisibility(gardenPath.isEmpty), for: .tabBar)
    }

    private var doctorContent: some View {
        DoctorFlowView(model: doctor) {
            tab = .home
=======
        VStack(spacing: 0) {
            tabContent
            if showsTabBar {
                GardenTabBar(
                    selected: tab,
                    showsAdd: tab == .home,
                    onSelect: select,
                    onAdd: addPlant
                )
                .padding(.horizontal, Theme.pad)
                .padding(.top, 6)
                .padding(.bottom, 15)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.gardenCanvas.ignoresSafeArea())
        .ignoresSafeArea(edges: .bottom)
        .sheet(isPresented: $showAdd) {
            addSheet
>>>>>>> Stashed changes
        }
        .toolbarVisibility(barVisibility(doctor.path.isEmpty), for: .tabBar)
    }

<<<<<<< Updated upstream
    private var fertiliserContent: some View {
=======
    private var showsTabBar: Bool {
        switch tab {
        case .home:
            return homePath.isEmpty
        case .garden:
            return gardenPath.isEmpty
        case .doctor:
            return doctor.path.isEmpty
        case .fertiliser:
            return true
        }
    }

    @ViewBuilder
    private var tabContent: some View {
        switch tab {
        case .home:
            HomeStackView(
                path: $homePath,
                displayName: auth.displayName,
                onAdd: addPlant
            )
        case .garden:
            GardenStackView(path: $gardenPath)
        case .doctor:
            DoctorFlowView(model: doctor) {
                tab = .home
            }
        case .fertiliser:
            emptyTab(
                title: "No fertiliser plan",
                message: "A plan shows up here after a plant needs one."
            )
        }
    }

    private func emptyTab(title: String, message: String) -> some View {
>>>>>>> Stashed changes
        SproutScrollScreen {
            SproutStateMessage(
                title: "No fertiliser plan",
                message: "A plan shows up here after a plant needs one.",
                retryTitle: nil,
                onRetry: nil
            )
        }
    }

<<<<<<< Updated upstream
    private func barVisibility(_ isRoot: Bool) -> Visibility {
        isRoot ? .automatic : .hidden
=======
    private func select(_ value: AppTab) {
        Haptics.tap()
        tab = value
>>>>>>> Stashed changes
    }

    private func addPlant() {
        Haptics.tap()
        showAdd = true
    }

    private var addSheet: some View {
        SproutScrollScreen {
            SproutStateMessage(
                title: "Add a plant",
                message: "Nothing is saved yet. Plants appear after your garden is connected.",
                retryTitle: "Close",
                onRetry: { showAdd = false }
            )
        }
        .presentationDetents([.medium])
    }
}
