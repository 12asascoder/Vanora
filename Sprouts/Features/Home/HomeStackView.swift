// xcode: set sdk=iOS

import SwiftUI

struct HomeStackView: View {
    @Binding var path: [GardenRoute]
    var displayName: String
    var onAdd: () -> Void = {}

    var body: some View {
        NavigationStack(path: $path) {
            HomeView(displayName: resolvedName, onAdd: onAdd)
                .navigationDestination(for: GardenRoute.self) { route in
                    GardenRouteView(route: route)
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
