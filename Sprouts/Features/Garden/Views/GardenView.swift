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
    @EnvironmentObject private var gardenStore: GardenStore
    @State private var filter: GardenFilter = .all

    private var visible: [GardenPlant] {
        switch filter {
        case .all: store.plants
        case .healthy: store.plants.filter { $0.status == .healthy }
        case .attention: store.plants.filter { $0.status == .attention }
        }
    }

    var body: some View {
        ZStack(alignment: .top) {
            GardenAnimationView(
                store: gardenStore,
                moment: .beds,
                showsLegend: true,
                allowsInteraction: true,
                contentMode: .fill
            )

            VStack(spacing: 0) {
                header
                chips
                Spacer(minLength: 0)
                listPanel
            }
        }
        .gardenScreen()
        .sproutHideNavBar()
    }

    private var header: some View {
        HStack {
            Text("My Garden")
                .font(GardenType.serifTitle(28))
                .foregroundColor(Palette.ink)
            Spacer()
            Button {
                Haptics.tap()
                router.gardenPath.append(GardenRoute.profile)
            } label: {
                Circle()
                    .fill(Palette.cream)
                    .frame(width: 40, height: 40)
                    .overlay(Circle().stroke(Palette.woodLight.opacity(0.7), lineWidth: 0.8))
                    .overlay(
                        PersonMarkShape()
                            .stroke(Palette.terracotta, style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
                            .frame(width: 16, height: 16)
                    )
                    .shadow(color: Palette.soilDark.opacity(0.18), radius: 4, y: 2)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Profile")
        }
        .padding(.horizontal, SproutTheme.Space.screen)
        .padding(.top, SproutTheme.Space.medium)
    }

    private var chips: some View {
        HStack(spacing: SproutTheme.Space.small) {
            gardenChip(
                title: "All (\(store.plants.count))",
                selected: filter == .all
            ) { filter = .all }
            gardenChip(
                title: "Healthy (\(store.healthyCount))",
                selected: filter == .healthy
            ) { filter = .healthy }
            gardenChip(
                title: "Attention (\(store.attentionCount))",
                selected: filter == .attention
            ) { filter = .attention }
        }
        .padding(.horizontal, SproutTheme.Space.screen)
        .padding(.top, 8)
    }

    private func gardenChip(title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: {
            Haptics.selection()
            action()
        }, label: {
            Text(title)
                .font(GardenType.roundedCaption(12))
                .foregroundColor(selected ? .white : Palette.ink)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Capsule().fill(selected ? Palette.terracotta : Palette.cream.opacity(0.92)))
                .overlay(Capsule().stroke(Palette.woodLight.opacity(0.6), lineWidth: 0.7))
        })
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
    }

    private var listPanel: some View {
        GardenPanel(cornerRadius: 20) {
            Group {
                if store.plants.isEmpty {
                    emptyBlock(
                        title: "No plants yet",
                        message: "Set plants during onboarding or tap + on Home.",
                        actionTitle: "Add a plant",
                        action: { router.isShowingAddPlant = true }
                    )
                } else if visible.isEmpty {
                    emptyBlock(
                        title: emptyTitle,
                        message: "Try another filter to see the rest of your garden.",
                        actionTitle: nil,
                        action: nil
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
                        .padding(.horizontal, 12)
                        .padding(.vertical, 12)
                    }
                    .frame(maxHeight: 280)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.bottom, 12)
    }

    private func emptyBlock(
        title: String,
        message: String,
        actionTitle: String?,
        action: (() -> Void)?
    ) -> some View {
        VStack(spacing: 10) {
            Text(title)
                .font(GardenType.serifHeading(17))
                .foregroundColor(Palette.ink)
            Text(message)
                .font(GardenType.roundedCaption(12))
                .foregroundColor(Palette.ink.opacity(0.65))
                .multilineTextAlignment(.center)
            if let actionTitle, let action {
                GardenTerracottaButton(title: actionTitle, action: action)
                    .padding(.horizontal, 24)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
    }

    private var emptyTitle: String {
        filter == .healthy ? "No healthy plants yet" : "Nothing needs attention"
    }
}

private struct PersonMarkShape: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        let head = CGRect(
            x: rect.midX - rect.width * 0.22,
            y: rect.minY,
            width: rect.width * 0.44,
            height: rect.height * 0.44
        )
        path.addEllipse(in: head)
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
