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
    @State private var showAdd = false
    @State private var homePath: [GardenRoute] = []
    @State private var gardenPath: [GardenRoute] = []

    var body: some View {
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
        }
        .toolbarVisibility(barVisibility(doctor.path.isEmpty), for: .tabBar)
    }

    private var fertiliserContent: some View {
        SproutScrollScreen {
            SproutStateMessage(
                title: "No fertiliser plan",
                message: "A plan shows up here after a plant needs one.",
                retryTitle: nil,
                onRetry: nil
            )
        }
    }

    private func barVisibility(_ isRoot: Bool) -> Visibility {
        isRoot ? .automatic : .hidden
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
