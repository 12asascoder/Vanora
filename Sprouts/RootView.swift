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
            Group {
                if store.session.showsMainApp {
                    MainTabView(store: store, router: router)
                } else {
                    OnboardingFlowView(store: store)
                }
            }
            .environment(store)
            .environment(router)
            if showsSplash {
                LaunchSplashView()
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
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
        .animation(.spring(duration: 0.45), value: store.session.hasCompletedOnboarding)
        .task {
            try? await Task.sleep(for: .milliseconds(900))
            withAnimation(.easeOut(duration: 0.32)) {
                showsSplash = false
            }
        }
    }
}

#Preview {
    RootView(store: .preview)
        .modelContainer(for: StoredProfile.self, inMemory: true)
}
