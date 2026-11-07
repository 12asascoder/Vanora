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
                .font(GardenType.serifHeading(18))
                .foregroundColor(Palette.ink)
                .padding(.horizontal, SproutTheme.Space.screen)
                .padding(.top, 4)
            Text("Recommended for you")
                .font(GardenType.roundedCaption(12))
                .foregroundColor(Palette.ink.opacity(0.65))
                .padding(.horizontal, SproutTheme.Space.screen)
            ScrollView {
                VStack(spacing: SproutTheme.Space.compact) {
                    if plants.isEmpty {
                        GardenPanel(cornerRadius: 16) {
                            VStack(spacing: 12) {
                                Text("No matches yet")
                                    .font(GardenType.serifHeading(17))
                                    .foregroundColor(Palette.ink)
                                Text("Try another purpose or growing space.")
                                    .font(GardenType.roundedCaption(12))
                                    .foregroundColor(Palette.ink.opacity(0.65))
                                GardenTerracottaButton(title: "Customize Preferences") {
                                    model.step = .purpose
                                }
                            }
                            .padding(20)
                            .frame(maxWidth: .infinity)
                        }
                        .frame(minHeight: 220)
                        .padding(.horizontal, SproutTheme.Space.screen)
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
                        .padding(.horizontal, SproutTheme.Space.screen)
                    }
                }
                .padding(.top, 4)
            }
            GardenTerracottaButton(title: "See my Garden", action: finish)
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
}
