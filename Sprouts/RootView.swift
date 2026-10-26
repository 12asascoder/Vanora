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

    var body: some View {
        TabView(selection: $tab) {
            Tab("Home", systemImage: "house.fill", value: AppTab.home) {
                HomeStackView(
                    path: $homePath,
                    displayName: auth.displayName,
                    onAdd: addPlant
                )
            }
            Tab("Garden", systemImage: "leaf.fill", value: AppTab.garden) {
                GardenStackView(path: $gardenPath)
            }
            Tab("Doctor", systemImage: "stethoscope", value: AppTab.doctor) {
                DoctorFlowView(model: doctor) {
                    tab = .home
                }
            }
            Tab("Fertiliser", systemImage: "drop.fill", value: AppTab.fertiliser) {
                fertiliser
            }
        }
        .tint(Theme.gardenPrimary)
        .tabBarMinimizeBehavior(.onScrollDown)
        .background(Theme.gardenCanvas.ignoresSafeArea())
        .onChange(of: tab) { _, _ in
            Haptics.tap()
        }
        .sheet(isPresented: $showAdd) {
            addSheet
        }
    }

    private var fertiliser: some View {
        SproutScrollScreen {
            SproutStateMessage(
                title: "No fertiliser plan",
                message: "A plan shows up here after a plant needs one.",
                retryTitle: nil,
                onRetry: nil
            )
        }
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
