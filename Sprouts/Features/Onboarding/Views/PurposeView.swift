import SwiftUI

struct PurposeView: View {
    @Bindable var store: AppStore
    @Bindable var model: OnboardingViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: SproutTheme.Space.medium) {
            OnboardingHeader(title: "What is your purpose?") {
                model.step = .space
            }
            ScrollView {
                VStack(spacing: SproutTheme.Space.compact) {
                    ForEach(PlantPurpose.allCases) { purpose in
                        purposeRow(purpose)
                    }
                }
                .padding(.horizontal, SproutTheme.Space.screen)
            }
            GardenTerracottaButton(
                title: "Find My Plants",
                enabled: model.canFindPlants
            ) {
                store.selectedPurposes = model.purposes
                store.selectedSpaces = model.spaces
                store.persistAll()
                model.selectedCatalog = []
                model.step = .recommended
            }
            .padding(.horizontal, SproutTheme.Space.screen)
            .padding(.bottom, 28)
        }
    }

    private func purposeRow(_ purpose: PlantPurpose) -> some View {
        let selected = model.purposes.contains(purpose)
        return Button(action: {
            Haptics.selection()
            model.togglePurpose(purpose)
            store.selectedPurposes = model.purposes
        }, label: {
            GardenPanel(cornerRadius: 16) {
                HStack(spacing: SproutTheme.Space.compact) {
                    purposeThumb(purpose)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(purpose.title)
                            .font(GardenType.serifHeading(16))
                            .foregroundColor(Palette.ink)
                        Text(purpose.subtitle)
                            .font(GardenType.roundedCaption(12))
                            .foregroundColor(Palette.ink.opacity(0.65))
                            .lineLimit(2)
                    }
                    Spacer(minLength: 0)
                    GardenSelectionMark(selected: selected)
                }
                .padding(12)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(selected ? Palette.terracotta : Color.clear, lineWidth: 2)
            }
        })
        .buttonStyle(.plain)
        .accessibilityLabel(purpose.title)
        .accessibilityHint(purpose.subtitle)
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
    }

    private func purposeThumb(_ purpose: PlantPurpose) -> some View {
        let kinds: [PlantKind] = [.aloeVera, .peaceLily, .fern, .tomato, .snakePlant, .tulsi, .moneyPlant]
        let index = abs(purpose.title.hashValue) % kinds.count
        return ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Palette.peach.opacity(0.35))
                .frame(width: 64, height: 64)
            PlantIllustrationView(
                kind: kinds[index],
                status: .healthy,
                height: 52,
                growth: 1,
                base: .pot,
                phase: Double(index) * 0.3
            )
            .accessibilityHidden(true)
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    PurposeView(store: .preview, model: OnboardingViewModel())
}
