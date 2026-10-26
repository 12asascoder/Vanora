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
        VStack(spacing: 0) {
            tabContent
            if showsTabBar {
                GardenTabBar(
                    selected: tab,
                    showsAdd: false,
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
        }
    }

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
            SproutScrollScreen {
                SproutStateMessage(
                    title: "No fertiliser plan",
                    message: "A plan shows up here after a plant needs one.",
                    retryTitle: nil,
                    onRetry: nil
                )
            }
        }
    }

    private func select(_ value: AppTab) {
        Haptics.tap()
        tab = value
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
