// xcode: set sdk=iOS

import SwiftUI

struct GardenView: View {
    @State private var filter: GardenFilter

    init(initialFilter: GardenFilter = .all) {
        _filter = State(initialValue: initialFilter)
    }

    var body: some View {
        GardenScroll {
            VStack(alignment: .leading, spacing: Theme.GardenSpace.stack) {
                header
                chips
                plantList
            }
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            Text("My Garden")
                .font(.largeTitle.weight(.bold))
                .foregroundStyle(Theme.gardenInk)
            Spacer()
            NavigationLink(value: GardenRoute.profile) {
                ProfileAvatarGlyph()
            }
            .buttonStyle(.plain)
        }
    }

    private var chips: some View {
        HStack(spacing: Theme.GardenSpace.tight) {
            ForEach(GardenFilter.allCases) { item in
                FilterChip(
                    title: chipTitle(item),
                    isSelected: filter == item,
                    action: { filter = item }
                )
            }
            Spacer(minLength: 0)
        }
    }

    private var plantList: some View {
        VStack(spacing: 10) {
            ForEach(GardenMockPlants.list(for: filter)) { plant in
                row(for: plant)
            }
        }
    }

    private func row(for plant: Plant) -> some View {
        NavigationLink(value: GardenRoute.plant(plant.id)) {
            PlantRowCard(plant: plant, style: .gardenAll)
        }
        .buttonStyle(.plain)
        .gardenZoomSource(GardenRoute.plant(plant.id))
    }

    private func chipTitle(_ item: GardenFilter) -> String {
        item.chipTitle(
            all: GardenMockPlants.all.count,
            healthy: GardenMockPlants.healthyOrdered.count,
            attention: GardenMockPlants.attentionOrdered.count
        )
    }
}

struct GardenStackView: View {
    @Binding var path: [GardenRoute]
    @Namespace private var zoom

    var body: some View {
        NavigationStack(path: $path) {
            GardenView()
                .environment(\.gardenZoomNamespace, zoom)
                .enablesInteractivePop()
                .navigationDestination(for: GardenRoute.self) { route in
                    GardenRouteView(route: route)
                        .environment(\.gardenZoomNamespace, zoom)
                        .gardenZoomDestination(route)
                }
        }
    }
}

#if DEBUG
#Preview("Garden All") {
    TabView {
        Tab("Garden", systemImage: "leaf.fill") {
            NavigationStack {
                GardenView()
                    .navigationDestination(for: GardenRoute.self) { route in
                        GardenRouteView(route: route)
                    }
            }
        }
    }
    .tint(Theme.gardenPrimary)
}

#Preview("Garden Healthy") {
    NavigationStack {
        GardenView(initialFilter: .healthy)
    }
}

#Preview("Garden Attention") {
    NavigationStack {
        GardenView(initialFilter: .attention)
    }
}
#endif
