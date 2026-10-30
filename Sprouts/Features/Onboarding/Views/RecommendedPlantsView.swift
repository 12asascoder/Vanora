import SwiftUI

struct RecommendedPlantsView: View {
    @Bindable var store: AppStore
    @Bindable var model: OnboardingViewModel

    private var plants: [CatalogPlant] {
        store.plantsService.recommended(purposes: model.purposes, spaces: model.spaces)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SproutTheme.Space.compact) {
            OnboardingHeader(title: "Set Plants") {
                model.step = .purpose
            }
            Text("Plants for your space")
                .font(SproutTheme.Typeface.titleSmall())
                .foregroundStyle(SproutTheme.textPrimary)
                .padding(.horizontal, SproutTheme.Space.screen)
                .padding(.top, 4)
            Text("Recommended for you")
                .font(SproutTheme.Typeface.caption())
                .foregroundStyle(SproutTheme.textSecondary)
                .padding(.horizontal, SproutTheme.Space.screen)
            ScrollView {
                VStack(spacing: SproutTheme.Space.compact) {
                    if plants.isEmpty {
                        EmptyStateView(
                            title: "No matches yet",
                            message: "Try another purpose or growing space.",
                            systemImage: "leaf",
                            actionTitle: "Customize Preferences",
                            action: { model.step = .purpose }
                        )
                        .frame(height: 280)
                    } else {
                        ForEach(plants) { plant in
                            RecommendedPlantRow(
                                plant: plant,
                                selected: model.selectedCatalog.contains(plant.id),
                                wishlisted: model.wishlistedCatalog.contains(plant.id),
                                onToggle: { model.toggleCatalog(plant.id) },
                                onBookmark: { model.toggleWishlist(plant.id) }
                            )
                        }
                    }
                }
                .padding(.horizontal, SproutTheme.Space.screen)
                .padding(.top, 4)
            }
            SproutPrimaryButton(title: "See my Garden", action: finish)
                .padding(.horizontal, SproutTheme.Space.screen)
                .padding(.bottom, 28)
        }
    }

    private func finish() {
        let chosen = plants.filter { model.selectedCatalog.contains($0.id) }
        store.completeOnboarding(with: chosen, wishlisted: model.wishlistedCatalog)
    }
}

#Preview {
    RecommendedPlantsView(store: .preview, model: OnboardingViewModel())
        .sproutScreen()
}
