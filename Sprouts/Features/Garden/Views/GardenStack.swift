import SwiftUI

struct GardenStack: View {
    @Bindable var store: AppStore
    @Bindable var router: AppRouter
    @Namespace private var zoom

    var body: some View {
        NavigationStack(path: $router.gardenPath) {
            GardenView(store: store, router: router, zoom: zoom)
                .navigationDestination(for: GardenRoute.self) { route in
                    switch route {
                    case .plantDetail(let id):
                        if let plant = store.plants.first(where: { $0.id == id }) {
                            PlantDetailView(plant: plant, store: store)
                                .navigationTransition(.zoom(sourceID: id, in: zoom))
                        } else {
                            ErrorStateView(message: "That plant is no longer in your garden.") {
                                router.gardenPath.removeLast()
                            }
                            .sproutScreen()
                        }
                    case .profile:
                        ProfileView(store: store, path: $router.gardenPath)
                    }
                }
                .navigationDestination(for: ProfileRoute.self) { route in
                    ProfileDestination(route: route, store: store)
                }
        }
    }
}
