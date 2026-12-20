import SwiftUI

// MARK: - Recipes section

/// The two recipe lists on Fertiliser home, behind one switch: recipes recommended for the plants in
/// My Garden, and the full catalogue. Both use the same card and the same recipe data.
struct FertiliserRecipesSection: View {
    /// Which list the switch shows.
    enum Mode: String, CaseIterable, Identifiable {
        case recommended = "Recommended"
        case explore = "Explore Recipes"

        var id: String { rawValue }
    }

    let store: FertiliserStore
    /// The plants in My Garden.
    let gardenPlants: [GardenPlant]
    var onOpenRecipe: (FertiliserRecipe.ID) -> Void

    @State private var mode: Mode = .recommended

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            FertiliserSegmentedSwitch(selection: $mode)
                .padding(.horizontal, 20)
            switch mode {
            case .recommended:
                recommendedRow
            case .explore:
                exploreRow
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: mode)
    }

    /// One card per recipe, listing every plant it suits. The evidence checks in the
    /// recommendation engine decide what appears; unsupported matches never make a card.
    @ViewBuilder private var recommendedRow: some View {
        let recommendations = store.recommendations(for: gardenPlants).recommendations
        if recommendations.isEmpty {
            Text("No recommendations available yet.")
                .font(.system(size: 14))
                .foregroundStyle(GardenPalette.inkTertiary)
                .frame(maxWidth: .infinity, minHeight: 80)
                .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(GardenPalette.surface))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(GardenPalette.border, lineWidth: 1)
                )
                .padding(.horizontal, 20)
                .transition(.opacity)
        } else {
            cardRow {
                ForEach(recommendations) { recommendation in
                    if let recipe = store.recipe(recommendation.recipeID) {
                        FertiliserRecipeCard(
                            recipe: recipe,
                            badge: "Recommended",
                            detail: Self.suitability(of: recommendation)
                        ) {
                            onOpenRecipe(recipe.id)
                        }
                    }
                }
            }
        }
    }

    /// The whole catalogue, in its existing order.
    private var exploreRow: some View {
        cardRow {
            ForEach(store.recipes) { recipe in
                FertiliserRecipeCard(recipe: recipe, badge: recipe.difficultyLabel, detail: recipe.cardTeaser) {
                    onOpenRecipe(recipe.id)
                }
            }
        }
    }

    private func cardRow<Cards: View>(@ViewBuilder cards: () -> Cards) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(alignment: .top, spacing: 14) {
                cards()
            }
            .scrollTargetLayout()
            .padding(.horizontal, 20)
            .padding(.vertical, 4)
        }
        .scrollTargetBehavior(.viewAligned)
        .transition(.opacity)
    }

    /// "Suitable for Rose and Basil".
    static func suitability(of recommendation: FertiliserRecommendation) -> String {
        let plants = (recommendation.suitablePlants + recommendation.conditionalPlants).uniquedInOrder()
        return "Suitable for \(plants.listed)"
    }
}

// MARK: - Switch

/// Two options on one line, styled like the rest of PlantPot: a sunken capsule with the selected
/// option raised on a white pill.
struct FertiliserSegmentedSwitch: View {
    @Binding var selection: FertiliserRecipesSection.Mode

    @Namespace private var highlight

    var body: some View {
        HStack(spacing: 4) {
            ForEach(FertiliserRecipesSection.Mode.allCases) { mode in
                let isSelected = mode == selection
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                        selection = mode
                    }
                } label: {
                    Text(mode.rawValue)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(isSelected ? GardenPalette.forest : GardenPalette.inkSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                        .frame(maxWidth: .infinity, minHeight: 40)
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(GardenPalette.surface)
                                    .shadow(color: GardenPalette.shadow.opacity(0.12), radius: 4, y: 2)
                                    .matchedGeometryEffect(id: "selection", in: highlight)
                            }
                        }
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(4)
        .background(Capsule().fill(GardenPalette.sunken))
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Recipes")
    }
}

// MARK: - Card

/// The recipe card used by both lists: artwork with a small label, category, name, one short line
/// and View recipe. Details, safety notes and sources stay on the recipe screen.
struct FertiliserRecipeCard: View {
    let recipe: FertiliserRecipe
    /// "Recommended", or the recipe's difficulty in Explore.
    let badge: String
    /// Which plants it suits (Recommended) or the recipe's short teaser (Explore).
    let detail: String
    var onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            VStack(alignment: .leading, spacing: 0) {
                ZStack(alignment: .topLeading) {
                    RecipeBackdrop(tint: recipe.tint)
                    RecipeArtView(art: recipe.art)
                        .padding(.horizontal, 10)
                        .padding(.top, 28)
                        .padding(.bottom, 8)
                    Text(badge)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(GardenPalette.forest)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Capsule().fill(GardenPalette.surface))
                        .padding(12)
                }
                .frame(height: 140)
                .frame(maxWidth: .infinity)

                VStack(alignment: .leading, spacing: 4) {
                    Text(recipe.typeLabel.uppercased())
                        .font(.system(size: 11, weight: .semibold))
                        .tracking(0.6)
                        .foregroundStyle(GardenPalette.inkTertiary)
                        .lineLimit(1)
                    Text(recipe.name)
                        .font(GardenFont.rounded(17))
                        .foregroundStyle(GardenPalette.ink)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    Text(detail)
                        .font(.system(size: 13))
                        .foregroundStyle(GardenPalette.inkSecondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: 8)
                    Text("View recipe")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(GardenPalette.surface)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(Capsule().fill(GardenPalette.forest))
                }
                .padding(.horizontal, 14)
                .padding(.top, 12)
                .padding(.bottom, 14)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .background(GardenPalette.surface)
            }
            .frame(width: 208, height: 316)
            .background(GardenPalette.surface)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(GardenPalette.border, lineWidth: 1)
            )
            .shadow(color: GardenPalette.shadow.opacity(0.08), radius: 10, y: 4)
        }
        .buttonStyle(GardenPressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(badge). \(recipe.typeLabel). \(recipe.name). \(detail)")
        .accessibilityHint("Opens the recipe.")
    }
}

extension Array where Element == String {
    /// "Rose, Basil and Tomato".
    var listed: String {
        switch count {
        case 0:
            return ""
        case 1:
            return self[0]
        default:
            return dropLast().joined(separator: ", ") + " and " + (last ?? "")
        }
    }
}

// MARK: - Previews

/// A garden plant for previews only.
private func previewPlant(_ name: String, catalogID: String, kind: GardenPlantKind) -> GardenPlant {
    GardenPlant(
        id: name,
        name: name,
        kind: kind,
        health: .thriving,
        spot: "Preview",
        base: ScenePoint(xUnits: 50, yUnits: 100),
        tagY: 88,
        catalogID: catalogID
    )
}

#Preview("Recipes") {
    let store = FertiliserStore(batches: [])
    let plants = [
        previewPlant("Tulsi", catalogID: "tulsi", kind: .tulsi),
        previewPlant("Money plant", catalogID: "money", kind: .moneyPlant),
        previewPlant("Aloe vera", catalogID: "aloe", kind: .aloeVera)
    ]
    ScrollView {
        FertiliserRecipesSection(store: store, gardenPlants: plants, onOpenRecipe: { _ in })
    }
    .background(GardenPalette.canvas)
}

#Preview("No recommendations") {
    FertiliserRecipesSection(store: FertiliserStore(batches: []), gardenPlants: [], onOpenRecipe: { _ in })
        .background(GardenPalette.canvas)
}
