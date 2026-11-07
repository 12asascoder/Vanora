import SwiftUI

struct MainTabView: View {
    @Bindable var store: AppStore
    @Bindable var router: AppRouter
    @StateObject private var gardenStore = GardenStore()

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
        .tint(Palette.terracotta)
        .tabBarMinimizeBehavior(.onScrollDown)
        .environmentObject(gardenStore)
        .background(Palette.skyTop.ignoresSafeArea())
        .onChange(of: router.selectedTab) { _, _ in
            Haptics.tap()
        }
        .fullScreenCover(isPresented: $router.isShowingAddPlant) {
            AddPlantFlowView(store: store, isPresented: $router.isShowingAddPlant)
                .environmentObject(gardenStore)
        }
    }
}

#Preview {
    MainTabView(store: .preview, router: AppRouter())
}
