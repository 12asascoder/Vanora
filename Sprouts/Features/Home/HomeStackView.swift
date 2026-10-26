// xcode: set sdk=iOS

import SwiftUI

struct HomeStackView: View {
    @Binding var path: [GardenRoute]
    var displayName: String
    var onAdd: () -> Void = {}
    var onOpenCare: ((Plant) -> Void)?
    @Namespace private var zoom

    init(
        path: Binding<[GardenRoute]>,
        displayName: String,
        onAdd: @escaping () -> Void = {},
        onOpenCare: ((Plant) -> Void)? = nil
    ) {
        _path = path
        self.displayName = displayName
        self.onAdd = onAdd
        self.onOpenCare = onOpenCare
    }

    init(
        path: Binding<[GardenRoute]>,
        displayName: String,
        onAdd: @escaping (Plant) -> Void,
        onOpenCare: ((Plant) -> Void)? = nil
    ) {
        _path = path
        self.displayName = displayName
        self.onAdd = {}
        self.onOpenCare = onOpenCare ?? onAdd
    }

    var body: some View {
        NavigationStack(path: $path) {
            HomeView(
                displayName: resolvedName,
                onAdd: onAdd,
                onOpenCare: onOpenCare
            )
            .environment(\.gardenZoomNamespace, zoom)
            .enablesInteractivePop()
            .navigationDestination(for: GardenRoute.self) { route in
                GardenRouteView(route: route)
                    .environment(\.gardenZoomNamespace, zoom)
                    .gardenZoomDestination(route)
            }
        }
    }

    private var resolvedName: String {
        displayName.isEmpty ? GardenMockData.profile.name : displayName
    }
}

struct GardenRouteView: View {
    var route: GardenRoute

    var body: some View {
        routeBody
            .toolbarVisibility(.hidden, for: .tabBar)
            .enablesInteractivePop()
    }

    @ViewBuilder
    private var routeBody: some View {
        switch route {
        case .profile:
            ProfileView()
        case .wishlist:
            WishlistView()
        case .reminders:
            CareRemindersView()
        case .plant(let plantID):
            PlantDetailView(plantID: plantID)
        }
    }
}
