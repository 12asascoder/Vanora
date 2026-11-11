import SwiftUI

enum GardenFilter: String, CaseIterable, Identifiable {
    case all
    case thriving
    case needsCare
    case recovering

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: "All"
        case .thriving: "Thriving"
        case .needsCare: "Needs care"
        case .recovering: "Recovering"
        }
    }

    var dotColor: Color? {
        switch self {
        case .all: nil
        case .thriving: PlantPotChrome.thriving
        case .needsCare: PlantPotChrome.needsCare
        case .recovering: PlantPotChrome.recovering
        }
    }
}

enum GardenPane: String, CaseIterable {
    case garden
    case list
}

struct GardenView: View {
    @Bindable var store: AppStore
    @Bindable var router: AppRouter
    var zoom: Namespace.ID
    @EnvironmentObject private var gardenStore: GardenStore
    @State private var filter: GardenFilter = .all
    @State private var pane: GardenPane = .garden

    private var thrivingCount: Int { store.healthyCount }
    private var needsCareCount: Int { store.attentionCount }
    private var recoveringCount: Int {
        gardenStore.plants.filter { $0.status == .recovering }.count
    }

    private var visible: [GardenPlant] {
        switch filter {
        case .all: store.plants
        case .thriving: store.plants.filter { $0.status == .healthy }
        case .needsCare: store.plants.filter { $0.status == .attention }
        case .recovering:
            store.plants.filter { plant in
                gardenStore.plants.contains {
                    $0.id == plant.id.uuidString && $0.status == .recovering
                }
            }
        }
    }

    private var subtitle: String {
        if store.plants.isEmpty {
            return "READY TO PLANT"
        }
        let count = store.plants.count
        let plantWord = count == 1 ? "PLANT" : "PLANTS"
        let care = needsCareCount
        if care == 0 {
            return "\(count) \(plantWord)"
        }
        let careWord = care == 1 ? "NEEDS" : "NEED"
        return "\(count) \(plantWord) · \(care) \(careWord) CARE TODAY"
    }

    private var gardenOwnerName: String {
        let name = store.greetingName
        return name == "there" ? "My" : name
    }

    var body: some View {
        ZStack(alignment: .top) {
            GardenAnimationView(
                store: gardenStore,
                moment: .beds,
                showsLegend: pane == .garden && store.plants.isEmpty == false,
                allowsInteraction: pane == .garden,
                contentMode: .fill
            )
            .environment(\.gardenAnimates, pane == .garden)
            .opacity(pane == .list ? 0.35 : 1)
            .allowsHitTesting(pane == .garden)
            .accessibilityHidden(pane != .garden)

            if pane == .list {
                LinearGradient(
                    colors: [
                        PlantPotChrome.cream.opacity(0.55),
                        PlantPotChrome.cream.opacity(0.92),
                        PlantPotChrome.cream
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                .allowsHitTesting(false)
            }

            VStack(spacing: 0) {
                GardenViewHeader(
                    subtitle: subtitle,
                    ownerName: gardenOwnerName,
                    onAdd: { router.isShowingAddPlant = true },
                    onProfile: { router.gardenPath.append(GardenRoute.profile) }
                )
                GardenViewControls(
                    pane: $pane,
                    filter: $filter,
                    plantCount: store.plants.count,
                    thrivingCount: thrivingCount,
                    needsCareCount: needsCareCount,
                    recoveringCount: recoveringCount
                )
                Spacer(minLength: 0)
                if pane == .list {
                    GardenListPane(
                        plants: store.plants,
                        visible: visible,
                        zoom: zoom,
                        onSelect: { plant in
                            router.gardenPath.append(GardenRoute.plantDetail(plant.id))
                        },
                        onSuggest: { router.isShowingAddPlant = true },
                        onAdd: { router.isShowingAddPlant = true }
                    )
                } else if store.plants.isEmpty {
                    GardenEmptyPrompt(
                        onSuggest: { router.isShowingAddPlant = true },
                        onAdd: { router.isShowingAddPlant = true }
                    )
                }
            }
            .background(alignment: .top) {
                LinearGradient(
                    colors: [
                        PlantPotChrome.cream.opacity(0.9),
                        PlantPotChrome.cream.opacity(0.45),
                        PlantPotChrome.cream.opacity(0)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 168)
                .allowsHitTesting(false)
            }
        }
        .gardenScreen()
        .sproutHideNavBar()
        .onAppear { gardenStore.sync(from: store.plants) }
        .onChange(of: store.plants) { _, plants in
            withAnimation(.easeInOut(duration: 0.25)) {
                gardenStore.sync(from: plants)
            }
        }
    }
}

#Preview {
    GardenStack(store: .preview, router: AppRouter())
        .environmentObject(GardenStore())
}
