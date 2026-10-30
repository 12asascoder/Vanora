import SwiftUI

struct FertilizerStack: View {
    @Bindable var store: AppStore
    @Bindable var router: AppRouter
    @StateObject private var batchStore = BatchStore()
    @StateObject private var navigation = SproutsNavigation()

    var body: some View {
        NavigationStack {
            FertilizerView()
                .toolbar(.hidden, for: .navigationBar)
                .toolbarVisibility(.hidden, for: .navigationBar)
        }
        .id(router.fertilizerRootTick)
        .environment(store)
        .environment(router)
        .environmentObject(batchStore)
        .environmentObject(navigation)
        .toolbarVisibility(.hidden, for: .navigationBar)
    }
}

#Preview {
    FertilizerStack(store: .preview, router: AppRouter())
}
