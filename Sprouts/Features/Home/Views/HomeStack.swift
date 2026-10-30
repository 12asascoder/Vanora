import SwiftUI

struct HomeStack: View {
    @Bindable var store: AppStore
    @Bindable var router: AppRouter
    @Namespace private var zoom

    var body: some View {
        NavigationStack(path: $router.homePath) {
            HomeView(store: store, router: router, zoom: zoom)
                .navigationDestination(for: HomeRoute.self) { route in
                    switch route {
                    case .plantDetail(let id):
                        if let plant = store.plants.first(where: { $0.id == id }) {
                            PlantDetailView(plant: plant, store: store)
                                .navigationTransition(.zoom(sourceID: id, in: zoom))
                        } else {
                            ErrorStateView(message: "That plant is no longer in your garden.") {
                                router.homePath.removeLast()
                            }
                            .sproutScreen()
                        }
                    case .profile:
                        ProfileView(store: store, path: $router.homePath)
                    }
                }
                .navigationDestination(for: ProfileRoute.self) { route in
                    ProfileDestination(route: route, store: store)
                }
        }
    }
}
