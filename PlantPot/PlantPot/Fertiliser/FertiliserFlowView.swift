import SwiftUI

/// The Fertiliser tab: home, explore, recipe, guided preparation and batch ready.
///
/// `path` is owned by the tab shell so it can hide the tab bar on pushed screens.
struct FertiliserFlowView: View {
    let store: FertiliserStore
    @Binding var path: [FertiliserRoute]
    /// The plants in My Garden, for recipe recommendations.
    var gardenPlants: [GardenPlant] = []

    var body: some View {
        NavigationStack(path: $path) {
            FertiliserHomeView(store: store, path: $path, gardenPlants: gardenPlants)
                .navigationDestination(for: FertiliserRoute.self) { route in
                    destination(for: route)
                }
        }
    }

    @ViewBuilder
    private func destination(for route: FertiliserRoute) -> some View {
        switch route {
        case .explore:
            FertiliserExploreView(store: store, path: $path)
        case .recipe(let recipeID):
            if let recipe = store.recipe(recipeID) {
                FertiliserRecipeView(recipe: recipe, store: store, path: $path)
            }
        case .preparation(let batchID):
            // Step-by-step screens have their own bottom button; the tab bar would cover it.
            FertiliserPrepView(store: store, batchID: batchID, path: $path)
                .toolbarVisibility(.hidden, for: .tabBar)
        case .ready(let recipeID):
            if let recipe = store.recipe(recipeID) {
                FertiliserReadyView(recipe: recipe, path: $path)
                    .toolbarVisibility(.hidden, for: .tabBar)
            }
        }
    }
}

#Preview("Fertiliser") {
    FertiliserPreviewHost()
}

/// Lets the Fertiliser flow run on its own in Xcode previews.
private struct FertiliserPreviewHost: View {
    @State private var path: [FertiliserRoute] = []
    @State private var store = FertiliserStore()

    var body: some View {
        FertiliserFlowView(store: store, path: $path)
    }
}
