import SwiftUI

struct MainTabView: View {
    @Bindable var store: AppStore
    @Bindable var router: AppRouter
    @StateObject private var gardenStore = GardenStore()
    @Environment(\.scenePhase) private var scenePhase

    /// Ambient garden clocks only run on Garden / Doctor when that tab is visible.
    private var ambientPaused: Bool {
        if scenePhase != .active { return true }
        switch router.selectedTab {
        case .garden, .doctor:
            return false
        case .home, .fertilizer:
            return true
        }
    }

    var body: some View {
        TabView(selection: $router.selectedTab) {
            Tab("Home", systemImage: "house.fill", value: AppTab.home) {
                HomeStack(store: store, router: router)
            }
            Tab("Garden", systemImage: "leaf.fill", value: AppTab.garden) {
                GardenStack(store: store, router: router)
            }
            Tab("Doctor", systemImage: "stethoscope", value: AppTab.doctor) {
                DoctorStack(store: store, router: router)
            }
            Tab("Fertiliser", systemImage: "drop.fill", value: AppTab.fertilizer) {
                FertilizerStack(store: store, router: router)
            }
        }
        .tint(PlantPotChrome.forest)
        .tabBarMinimizeBehavior(.onScrollDown)
        .environmentObject(gardenStore)
        .environment(\.gardenAmbientPaused, ambientPaused)
        .background(PlantPotChrome.cream.ignoresSafeArea())
        .onAppear { gardenStore.sync(from: store.plants) }
        .onChange(of: store.plants) { _, plants in
            gardenStore.sync(from: plants)
        }
        .onChange(of: router.selectedTab) { _, _ in
            Haptics.tap()
        }
        .fullScreenCover(isPresented: $router.isShowingAddPlant) {
            AddPlantFlowView(store: store, isPresented: $router.isShowingAddPlant)
                .environmentObject(gardenStore)
        }
        .transaction { transaction in
            // Keep tab switches snappy — don't inherit heavy springs from ancestors.
            if transaction.animation != nil {
                transaction.animation = .easeInOut(duration: 0.22)
            }
        }
    }
}

#Preview {
    MainTabView(store: .preview, router: AppRouter())
}
