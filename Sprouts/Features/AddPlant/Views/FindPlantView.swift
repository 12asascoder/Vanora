import SwiftUI

struct FindPlantView: View {
    @Bindable var store: AppStore
    @Bindable var model: OnboardingViewModel
    var onClose: (() -> Void)?
    @State private var query = ""

    private let popularNames = [
        "Snake Plant", "Areca Palm", "Aloe Vera", "Cactus", "Hibiscus", "Monstera"
    ]

    private var filtered: [CatalogPlant] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return popularNames.compactMap { name in
                store.catalog.first { $0.name == name }
            }
        }
        return store.catalog.filter {
            $0.name.localizedCaseInsensitiveContains(trimmed)
                || $0.scientificName.localizedCaseInsensitiveContains(trimmed)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SproutTheme.Space.medium) {
            OnboardingHeader(title: "Find your plant") {
                goBack()
            }
            searchField
            Text("POPULAR PLANTS")
                .font(SproutTheme.Typeface.chip())
                .foregroundStyle(SproutTheme.textTertiary)
                .padding(.horizontal, SproutTheme.Space.screen)
            list
            SproutPrimaryButton(
                title: "Add this plant",
                enabled: model.identifiedPlant != nil,
                action: addSelected
            )
            .padding(.horizontal, SproutTheme.Space.screen)
            .padding(.bottom, 28)
        }
    }

    private var searchField: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(SproutTheme.textTertiary)
            TextField("Search plant name...", text: $query)
                .font(SproutTheme.Typeface.body())
                .foregroundStyle(SproutTheme.textPrimary)
        }
        .padding(.horizontal, SproutTheme.Space.medium)
        .padding(.vertical, 12)
        .background(SproutTheme.card)
        .clipShape(Capsule())
        .padding(.horizontal, SproutTheme.Space.screen)
    }

    @ViewBuilder
    private var list: some View {
        if filtered.isEmpty {
            EmptyStateView(
                title: "No plants match",
                message: "Try another name or pick from popular plants.",
                systemImage: "leaf"
            )
        } else {
            ScrollView {
                VStack(spacing: SproutTheme.Space.compact) {
                    ForEach(filtered) { plant in
                        popularRow(plant)
                    }
                }
                .padding(.horizontal, SproutTheme.Space.screen)
            }
        }
    }

    private func popularRow(_ plant: CatalogPlant) -> some View {
        let selected = model.identifiedPlant?.id == plant.id
        return Button {
            Haptics.selection()
            model.identifiedPlant = plant
            model.identifiedPhoto = nil
        } label: {
            HStack(spacing: SproutTheme.Space.compact) {
                Image.sproutPlant(plant.imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 56, height: 56)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(plant.name)
                        .font(SproutTheme.Typeface.heading())
                        .foregroundStyle(SproutTheme.textPrimary)
                    Text(plant.scientificName)
                        .font(SproutTheme.Typeface.caption())
                        .foregroundStyle(SproutTheme.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(SproutTheme.textTertiary)
            }
            .padding(12)
            .background(SproutTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: SproutTheme.Radius.row, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: SproutTheme.Radius.row, style: .continuous)
                    .stroke(selected ? SproutTheme.stroke : Color.clear, lineWidth: 2)
            }
        }
        .buttonStyle(.plain)
    }

    private func goBack() {
        if let onClose, model.identifiedPlant == nil {
            onClose()
        } else {
            model.step = .onboardChoice
        }
    }

    private func addSelected() {
        model.keepReturnStep = .find
        model.step = .keep
    }
}

#Preview {
    FindPlantView(store: .preview, model: OnboardingViewModel())
        .sproutScreen()
}
