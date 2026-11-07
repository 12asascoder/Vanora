import SwiftData
import SwiftUI

struct RootView: View {
    @Bindable var store: AppStore
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @State private var router = AppRouter()
    @State private var showsSplash = true

    var body: some View {
        ZStack {
            // Never mount the real app under the splash — avoids two garden graphs at once.
            if showsSplash {
                LaunchSplashView()
                    .transition(.opacity)
                    .zIndex(1)
            } else if store.session.showsMainApp {
                MainTabView(store: store, router: router)
                    .environment(store)
                    .environment(router)
                    .transition(.opacity)
            } else {
                OnboardingFlowView(store: store)
                    .environment(store)
                    .environment(router)
                    .transition(.opacity)
            }
        }
        .background(Color("PlantPotCream").ignoresSafeArea())
        .onAppear {
            store.attach(context: modelContext)
            SproutTheme.fontScale = CGFloat(store.fontScale)
            Task { await store.bootstrapNetwork() }
        }
        .onChange(of: store.fontScale) { _, value in
            SproutTheme.fontScale = CGFloat(value)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                Task { await store.bootstrapNetwork() }
            }
        }
        .task {
            // Short branded beat, then hand off cleanly.
            try? await Task.sleep(for: .milliseconds(720))
            withAnimation(.easeOut(duration: 0.28)) {
                showsSplash = false
            }
        }
    }
}

#Preview {
    RootView(store: .preview)
        .modelContainer(for: StoredProfile.self, inMemory: true)
}
