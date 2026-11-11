import SwiftUI

struct GardenViewHeader: View {
    var subtitle: String
    var ownerName: String
    var onAdd: () -> Void
    var onProfile: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(subtitle)
                    .font(PlantPotChrome.caption(11))
                    .foregroundColor(PlantPotChrome.ink.opacity(0.78))
                    .tracking(0.8)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Text("\(ownerName)’s garden")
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
                GardenCircleButton(kind: .plus, accessibilityName: "Add plant", action: onAdd)
                Button {
                    Haptics.tap()
                    onProfile()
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
        }
        .padding(.horizontal, SproutTheme.Space.screen)
        .padding(.top, SproutTheme.Space.medium)
        .zIndex(1)
    }
}

struct GardenViewControls: View {
    @Binding var pane: GardenPane
    @Binding var filter: GardenFilter
    var plantCount: Int
    var thrivingCount: Int
    var needsCareCount: Int
    var recoveringCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            paneToggle
            if plantCount > 0 {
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
                filterChip(.all, count: plantCount, showTitle: true)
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
}

struct GardenEmptyPrompt: View {
    var onSuggest: () -> Void
    var onAdd: () -> Void

    var body: some View {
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
                PlantPotSecondaryButton(title: "Suggest plants", action: onSuggest)
                PlantPotPrimaryButton(title: "Add my plant", action: onAdd)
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
}

struct GardenListPane: View {
    var plants: [GardenPlant]
    var visible: [GardenPlant]
    var zoom: Namespace.ID
    var onSelect: (GardenPlant) -> Void
    var onSuggest: () -> Void
    var onAdd: () -> Void

    var body: some View {
        Group {
            if plants.isEmpty {
                GardenEmptyPrompt(onSuggest: onSuggest, onAdd: onAdd)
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
                                onSelect(plant)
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
