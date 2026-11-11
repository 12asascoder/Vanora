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

private enum GardenPane: String, CaseIterable {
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
                header
                controlsRow
                Spacer(minLength: 0)
                if pane == .list {
                    listBody
                } else if store.plants.isEmpty {
                    emptyCard
                }
            }
            .background(alignment: .top) {
                // Soft cream wash so header type never fights the cottage roof.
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

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(subtitle)
                    .font(PlantPotChrome.caption(11))
                    .foregroundColor(PlantPotChrome.ink.opacity(0.78))
                    .tracking(0.8)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Text("\(gardenOwnerName)’s garden")
                    .font(PlantPotChrome.title(28))
                    .foregroundColor(PlantPotChrome.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(PlantPotChrome.cream)
                    .shadow(color: Color.black.opacity(0.12), radius: 10, y: 3)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(PlantPotChrome.forest.opacity(0.1), lineWidth: 1)
            )
            Spacer(minLength: 8)
            HStack(spacing: 10) {
                GardenCircleButton(kind: .plus, accessibilityName: "Add plant") {
                    router.isShowingAddPlant = true
                }
                profileButton
            }
        }
        .padding(.horizontal, SproutTheme.Space.screen)
        .padding(.top, SproutTheme.Space.medium)
        .zIndex(1)
    }

    private var profileButton: some View {
        Button {
            Haptics.tap()
            router.gardenPath.append(GardenRoute.profile)
        } label: {
            Circle()
                .fill(PlantPotChrome.card.opacity(0.96))
                .frame(width: 40, height: 40)
                .overlay(Circle().stroke(PlantPotChrome.forest.opacity(0.18), lineWidth: 1))
                .overlay {
                    Image(systemName: "person")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(PlantPotChrome.ink)
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Profile")
    }

    private var gardenOwnerName: String {
        let name = store.greetingName
        return name == "there" ? "My" : name
    }

    private var controlsRow: some View {
        VStack(alignment: .leading, spacing: 10) {
            paneToggle
            if store.plants.isEmpty == false {
                statusChips
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, SproutTheme.Space.screen)
        .padding(.top, 12)
        .zIndex(1)
    }

    private var paneToggle: some View {
        HStack(spacing: 0) {
            paneTab("Garden", selected: pane == .garden) { pane = .garden }
            paneTab("List", selected: pane == .list) { pane = .list }
        }
        .padding(4)
        .fixedSize(horizontal: true, vertical: true)
        .background(
            Capsule()
                .fill(PlantPotChrome.card)
                .shadow(color: Color.black.opacity(0.1), radius: 8, y: 2)
        )
        .overlay(Capsule().stroke(PlantPotChrome.forest.opacity(0.12), lineWidth: 1))
    }

    private func paneTab(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: {
            Haptics.selection()
            withAnimation(.easeInOut(duration: 0.22)) {
                action()
            }
        }, label: {
            Text(title)
                .font(PlantPotChrome.caption(13))
                .foregroundColor(selected ? .white : PlantPotChrome.ink)
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Capsule().fill(selected ? PlantPotChrome.forest : Color.clear))
        })
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
    }

    private var statusChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterChip(.all, count: store.plants.count, showTitle: true)
                filterChip(.thriving, count: thrivingCount, showTitle: false)
                filterChip(.needsCare, count: needsCareCount, showTitle: false)
                filterChip(.recovering, count: recoveringCount, showTitle: false)
            }
            .padding(.vertical, 2)
        }
    }

    private func filterChip(_ item: GardenFilter, count: Int, showTitle: Bool) -> some View {
        let selected = filter == item
        return Button {
            Haptics.selection()
            withAnimation(.easeInOut(duration: 0.2)) {
                filter = item
            }
        } label: {
            HStack(spacing: 6) {
                if let color = item.dotColor {
                    Circle().fill(color).frame(width: 7, height: 7)
                }
                Text(showTitle ? "\(item.title) \(count)" : "\(count)")
                    .font(PlantPotChrome.caption(12))
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
            }
            .foregroundColor(selected ? .white : PlantPotChrome.ink)
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(
                Capsule()
                    .fill(selected ? PlantPotChrome.forest : PlantPotChrome.card)
                    .shadow(color: Color.black.opacity(0.08), radius: 6, y: 2)
            )
            .overlay(Capsule().stroke(PlantPotChrome.forest.opacity(selected ? 0 : 0.12), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .fixedSize()
        .layoutPriority(1)
        .accessibilityLabel("\(item.title) \(count)")
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
    }

    private var emptyCard: some View {
        VStack(spacing: 14) {
            Image(systemName: "leaf.fill")
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(PlantPotChrome.forest)
                .padding(12)
                .background(Circle().fill(PlantPotChrome.sage.opacity(0.35)))
            Text("Your beds are ready")
                .font(PlantPotChrome.heading(18))
                .foregroundColor(PlantPotChrome.ink)
            Text("Add your first plant and it will grow right here in your garden.")
                .font(PlantPotChrome.body(14))
                .foregroundColor(PlantPotChrome.muted)
                .multilineTextAlignment(.center)
            HStack(spacing: 10) {
                PlantPotSecondaryButton(title: "Suggest plants") {
                    router.isShowingAddPlant = true
                }
                PlantPotPrimaryButton(title: "Add my plant") {
                    router.isShowingAddPlant = true
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(PlantPotChrome.card.opacity(0.96))
                .shadow(color: Color.black.opacity(0.08), radius: 12, y: 4)
        )
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
        .transition(.opacity.combined(with: .move(edge: .bottom)))
    }

    private var listBody: some View {
        Group {
            if store.plants.isEmpty {
                emptyCard
            } else if visible.isEmpty {
                Text("Nothing in this filter yet.")
                    .font(PlantPotChrome.body(15))
                    .foregroundColor(PlantPotChrome.muted)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(visible) { plant in
                            GardenListRow(plant: plant, showsStatus: true) {
                                router.gardenPath.append(GardenRoute.plantDetail(plant.id))
                            }
                            .matchedTransitionSource(id: plant.id, in: zoom)
                        }
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .fill(PlantPotChrome.cream.opacity(0.97))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
                    )
                    .padding(.horizontal, 12)
                    .padding(.top, 12)
                    .padding(.bottom, SproutTheme.Space.bottomBar)
                }
            }
        }
    }
}

#Preview {
    GardenStack(store: .preview, router: AppRouter())
        .environmentObject(GardenStore())
}
