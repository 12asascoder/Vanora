import SwiftUI

enum GardenFilter: String, CaseIterable, Identifiable {
    case all
    case healthy
    case attention

    var id: String { rawValue }
}

struct GardenView: View {
    @Bindable var store: AppStore
    @Bindable var router: AppRouter
    var zoom: Namespace.ID
    @State private var filter: GardenFilter = .all

    private var visible: [GardenPlant] {
        switch filter {
        case .all: store.plants
        case .healthy: store.plants.filter { $0.status == .healthy }
        case .attention: store.plants.filter { $0.status == .attention }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SproutTheme.Space.medium) {
            header
            chips
            list
        }
        .sproutScreen()
        .sproutHideNavBar()
    }

    private var header: some View {
        HStack {
            Text("My Garden")
                .font(SproutTheme.Typeface.title())
                .foregroundStyle(SproutTheme.textPrimary)
            Spacer()
            SproutCircleIconButton(systemName: "person.fill", accessibilityName: "Profile") {
                router.gardenPath.append(GardenRoute.profile)
            }
        }
        .padding(.horizontal, SproutTheme.Space.screen)
        .padding(.top, SproutTheme.Space.medium)
    }

    private var chips: some View {
        HStack(spacing: SproutTheme.Space.small) {
            FilterChip(
                title: "All (\(store.plants.count))",
                selected: filter == .all
            ) { filter = .all }
            FilterChip(
                title: "Healthy (\(store.healthyCount))",
                selected: filter == .healthy
            ) { filter = .healthy }
            FilterChip(
                title: "Attention (\(store.attentionCount))",
                selected: filter == .attention
            ) { filter = .attention }
        }
        .padding(.horizontal, SproutTheme.Space.screen)
    }

    @ViewBuilder
    private var list: some View {
        if store.plants.isEmpty {
            EmptyStateView(
                title: "No plants yet",
                message: "Set plants during onboarding or tap + on Home.",
                systemImage: "leaf",
                actionTitle: "Add a plant",
                action: { router.isShowingAddPlant = true }
            )
        } else if visible.isEmpty {
            EmptyStateView(
                title: emptyTitle,
                message: "Try another filter to see the rest of your garden.",
                systemImage: "leaf"
            )
        } else {
            ScrollView {
                VStack(spacing: SproutTheme.Space.compact) {
                    ForEach(visible) { plant in
                        GardenListRow(plant: plant, showsStatus: filter == .all) {
                            router.gardenPath.append(GardenRoute.plantDetail(plant.id))
                        }
                        .matchedTransitionSource(id: plant.id, in: zoom)
                    }
                }
                .padding(.horizontal, SproutTheme.Space.screen)
                .padding(.bottom, SproutTheme.Space.bottomBar)
            }
        }
    }

    private var emptyTitle: String {
        filter == .healthy ? "No healthy plants yet" : "Nothing needs attention"
    }
}

#Preview {
    GardenStack(store: .preview, router: AppRouter())
}
