import SwiftUI

enum AppTab: Hashable {
    case home
    case garden
    case doctor
    case fertiliser
}

struct RootView: View {
    @Environment(\.colorScheme) private var scheme
    @Bindable var auth: AuthSessionModel
    @Bindable var doctor: DoctorModel
    @State private var tab = AppTab.home
    @State private var showAdd = false

    var body: some View {
        VStack(spacing: 0) {
            tabContent
            if showsTabBar {
                tabBar
                    .padding(.horizontal, Theme.pad)
                    .padding(.top, 6)
                    .padding(.bottom, 15)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.canvas(scheme).ignoresSafeArea())
        .ignoresSafeArea(edges: .bottom)
        .sheet(isPresented: $showAdd) {
            addSheet
        }
    }

    private var showsTabBar: Bool {
        tab != .doctor || doctor.path.isEmpty
    }

    @ViewBuilder
    private var tabContent: some View {
        switch tab {
        case .home:
            HomeView(content: homeContent, status: ScreenStatus(), onRetry: {})
        case .garden:
            emptyTab(
                title: "No plants in the garden",
                message: "Plants you add will be listed here."
            )
        case .doctor:
            DoctorFlowView(model: doctor) {
                tab = .home
            }
        case .fertiliser:
            emptyTab(
                title: "No fertiliser plan",
                message: "A plan shows up here after a plant needs one."
            )
        }
    }

    private var homeContent: HomeContent {
        var content = HomeContent.empty
        content.name = auth.displayName
        return content
    }

    private func emptyTab(title: String, message: String) -> some View {
        SproutScrollScreen {
            SproutStateMessage(title: title, message: message, retryTitle: nil, onRetry: nil)
        }
    }

    private var tabBar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 0) {
                tabButton(.home, "house.fill", "Home")
                tabButton(.garden, "leaf.fill", "Garden")
                tabButton(.doctor, "stethoscope", "Doctor")
                tabButton(.fertiliser, "drop.fill", "Fertiliser")
            }
            .padding(6)
            .background(Theme.card(scheme), in: Capsule())
            .shadow(color: .black.opacity(0.08), radius: 16, y: 6)
            if tab == .home {
                Button(action: addPlant) {
                    Image(systemName: "plus")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(width: 58, height: 58)
                        .background(Theme.primary, in: Circle())
                        .shadow(color: Theme.primary.opacity(0.25), radius: 8, y: 4)
                }
                .accessibilityLabel("Add plant")
            }
        }
    }

    private func tabButton(_ value: AppTab, _ symbol: String, _ title: String) -> some View {
        let selected = tab == value
        return Button(
            action: { select(value) },
            label: {
                VStack(spacing: 3) {
                    Image(systemName: symbol)
                        .font(.body.weight(.semibold))
                    Text(title)
                        .font(.caption2.weight(.semibold))
                }
                .frame(maxWidth: .infinity, minHeight: 52)
                .foregroundStyle(selected ? Theme.primary : Theme.ink(scheme))
                .background {
                    if selected {
                        Capsule().fill(Theme.chip)
                    }
                }
            }
        )
        .accessibilityLabel(title)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func select(_ value: AppTab) {
        Haptics.tap()
        tab = value
    }

    private func addPlant() {
        Haptics.tap()
        showAdd = true
    }

    private var addSheet: some View {
        SproutScrollScreen {
            SproutStateMessage(
                title: "Add a plant",
                message: "Nothing is saved yet. Plants appear after your garden is connected.",
                retryTitle: "Close",
                onRetry: { showAdd = false }
            )
        }
        .presentationDetents([.medium])
    }
}
