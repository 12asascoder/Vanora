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
            SproutPrimaryButton(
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
            HStack(spacing: SproutTheme.Space.compact) {
                Image.sproutPlant(purpose.imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 64, height: 64)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                VStack(alignment: .leading, spacing: 4) {
                    Text(purpose.title)
                        .font(SproutTheme.Typeface.heading())
                        .foregroundStyle(SproutTheme.textPrimary)
                    Text(purpose.subtitle)
                        .font(SproutTheme.Typeface.caption())
                        .foregroundStyle(SproutTheme.textSecondary)
                        .lineLimit(2)
                }
                Spacer(minLength: 0)
                selectionMark(selected: selected)
            }
            .padding(12)
            .background(SproutTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: SproutTheme.Radius.card, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: SproutTheme.Radius.card, style: .continuous)
                    .stroke(selected ? SproutTheme.stroke : Color.clear, lineWidth: 2)
            }
        })
        .buttonStyle(.plain)
    }

    private func selectionMark(selected: Bool) -> some View {
        ZStack {
            Circle()
                .stroke(selected ? SproutTheme.primary : SproutTheme.strokeMuted, lineWidth: 2)
                .frame(width: 26, height: 26)
            if selected {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(SproutTheme.primary)
            }
        }
    }
}

#Preview {
    PurposeView(store: .preview, model: OnboardingViewModel())
        .sproutScreen()
}
