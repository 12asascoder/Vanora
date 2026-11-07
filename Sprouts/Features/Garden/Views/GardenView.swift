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
    /// App plant model has healthy/attention today; recovering is reserved for recovery plans.
    private var recoveringCount: Int { 0 }

    private var visible: [GardenPlant] {
        switch filter {
        case .all: store.plants
        case .thriving: store.plants.filter { $0.status == .healthy }
        case .needsCare: store.plants.filter { $0.status == .attention }
        case .recovering: []
        }
    }

    private var subtitle: String {
        if store.plants.isEmpty {
            return "READY TO PLANT"
        }
        let care = needsCareCount
        if care == 0 {
            return "\(store.plants.count) PLANTS"
        }
        return "\(store.plants.count) PLANTS · \(care) NEED CARE TODAY"
    }

    var body: some View {
        ZStack(alignment: .top) {
            // Keep the scene mounted; freeze clocks on List so pane toggles stay smooth.
            GardenAnimationView(
                store: gardenStore,
                moment: .beds,
                showsLegend: pane == .garden && store.plants.isEmpty == false,
                allowsInteraction: pane == .garden,
                contentMode: .fill
            )
            .environment(\.gardenAnimates, pane == .garden)
            .opacity(pane == .garden ? 1 : 0)
            .allowsHitTesting(pane == .garden)
            .accessibilityHidden(pane != .garden)

            if pane == .list {
                PlantPotChrome.cream.ignoresSafeArea()
            }

            VStack(spacing: 0) {
                header
                paneToggle
                if store.plants.isEmpty == false {
                    statusChips
                }
                Spacer(minLength: 0)
                if pane == .list {
                    listBody
                } else if store.plants.isEmpty {
                    emptyCard
                }
            }
        }
        .gardenScreen()
        .sproutHideNavBar()
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(subtitle)
                        .font(PlantPotChrome.caption(11))
                        .foregroundColor(PlantPotChrome.muted)
                        .tracking(0.8)
                    Text("\(gardenOwnerName)'s garden")
                        .font(PlantPotChrome.title(28))
                        .foregroundColor(PlantPotChrome.ink)
                }
                Spacer()
                HStack(spacing: 10) {
                    circleButton(plus: true) {
                        router.isShowingAddPlant = true
                    }
                    .accessibilityLabel("Add plant")
                    circleButton(plus: false) {
                        router.gardenPath.append(GardenRoute.profile)
                    }
                    .accessibilityLabel("Profile")
                }
            }
        }
        .padding(.horizontal, SproutTheme.Space.screen)
        .padding(.top, SproutTheme.Space.medium)
    }

    private var gardenOwnerName: String {
        let name = store.greetingName
        return name == "there" ? "My" : name
    }

    private var paneToggle: some View {
        HStack(spacing: 0) {
            paneTab("Garden", selected: pane == .garden) { pane = .garden }
            paneTab("List", selected: pane == .list) { pane = .list }
        }
        .padding(4)
        .background(Capsule().fill(PlantPotChrome.card.opacity(0.92)))
        .overlay(Capsule().stroke(PlantPotChrome.forest.opacity(0.12), lineWidth: 1))
        .padding(.horizontal, SproutTheme.Space.screen)
        .padding(.top, 12)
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
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Capsule().fill(selected ? PlantPotChrome.forest : Color.clear))
        })
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
    }

    private var statusChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterChip(.all, count: store.plants.count)
                filterChip(.thriving, count: thrivingCount)
                filterChip(.needsCare, count: needsCareCount)
                filterChip(.recovering, count: recoveringCount)
            }
            .padding(.horizontal, SproutTheme.Space.screen)
        }
        .padding(.top, 12)
    }

    private func filterChip(_ item: GardenFilter, count: Int) -> some View {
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
                Text("\(item.title) \(count)")
                    .font(PlantPotChrome.caption(12))
            }
            .foregroundColor(selected ? .white : PlantPotChrome.ink)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Capsule().fill(selected ? PlantPotChrome.forest : PlantPotChrome.card.opacity(0.92)))
            .overlay(Capsule().stroke(PlantPotChrome.forest.opacity(selected ? 0 : 0.12), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
    }

    private var emptyCard: some View {
        VStack(spacing: 14) {
            Text("Your beds are ready. Add your first plant and it will grow right here in your garden.")
                .font(PlantPotChrome.body(15))
                .foregroundColor(PlantPotChrome.ink)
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
        .transition(.scale(scale: 0.8).combined(with: .opacity))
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
                    .padding(.horizontal, SproutTheme.Space.screen)
                    .padding(.top, 12)
                    .padding(.bottom, SproutTheme.Space.bottomBar)
                }
            }
        }
    }

    private func circleButton(plus: Bool, action: @escaping () -> Void) -> some View {
        Button(action: {
            Haptics.tap()
            action()
        }, label: {
            Circle()
                .fill(PlantPotChrome.forest)
                .frame(width: 40, height: 40)
                .overlay {
                    if plus {
                        PlusGlyph()
                            .stroke(Color.white, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                            .frame(width: 14, height: 14)
                    } else {
                        PersonGlyph()
                            .stroke(Color.white, style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
                            .frame(width: 14, height: 14)
                    }
                }
        })
        .buttonStyle(.plain)
    }
}

private struct PlusGlyph: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}

private struct PersonGlyph: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addEllipse(
            in: CGRect(
                x: rect.midX - rect.width * 0.22,
                y: rect.minY,
                width: rect.width * 0.44,
                height: rect.height * 0.44
            )
        )
        path.move(to: CGPoint(x: rect.minX + rect.width * 0.12, y: rect.maxY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX - rect.width * 0.12, y: rect.maxY),
            control: CGPoint(x: rect.midX, y: rect.midY)
        )
        return path
    }
}

#Preview {
    GardenStack(store: .preview, router: AppRouter())
        .environmentObject(GardenStore())
}
