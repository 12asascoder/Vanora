import SwiftUI

// MARK: - Recommended section

/// Recipes matched to the plants in My Garden, shown in the same card row as Explore recipes.
struct FertiliserRecommendedSection: View {
    let result: FertiliserRecommendationResult
    let store: FertiliserStore
    var onOpenRecipe: (FertiliserRecipe.ID) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Recommended for your garden")
                .font(GardenFont.rounded(19))
                .foregroundStyle(GardenPalette.ink)
                .accessibilityAddTraits(.isHeader)
                .padding(.horizontal, 20)
            if let notice {
                notice
                    .padding(.horizontal, 20)
            }
            if !result.recommendations.isEmpty {
                cardRow
            }
            if !result.avoidNotes.isEmpty {
                FertiliserAvoidList(notes: result.avoidNotes, store: store)
                    .padding(.horizontal, 20)
            }
            notes
                .padding(.horizontal, 20)
        }
    }

    private var cardRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: 14) {
                ForEach(result.recommendations) { recommendation in
                    if let recipe = store.recipe(recommendation.recipeID) {
                        FertiliserRecommendedRecipeCard(recipe: recipe, recommendation: recommendation) {
                            onOpenRecipe(recipe.id)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 2)
        }
    }

    /// The one message shown when there is nothing to suggest.
    private var notice: SetupNotice? {
        if result.isGardenEmpty {
            return SetupNotice(
                symbol: "leaf",
                text: Text("\(Text("No plants yet. ").bold())Add plants to My Garden to see recipes matched to them.")
            )
        }
        if result.isDataMissing {
            return SetupNotice(
                symbol: "exclamationmark.triangle",
                text: Text("Recommendations are unavailable because the research data could not be loaded."),
                tone: .warning
            )
        }
        if result.recommendations.isEmpty {
            return SetupNotice(
                symbol: "leaf",
                text: Text(
                    "\(Text("Nothing well supported yet. ").bold())No recipe has enough evidence for your plants."
                )
            )
        }
        return nil
    }

    private var notes: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !result.plantsWithoutMatch.isEmpty {
                noteLine(
                    symbol: "minus.circle",
                    text: "No sufficiently supported preparation for \(result.plantsWithoutMatch.listed)."
                )
            }
            if !result.plantsNotResearched.isEmpty {
                noteLine(symbol: "book.closed", text: "Not researched yet: \(result.plantsNotResearched.listed).")
            }
            if !result.plantsResting.isEmpty {
                noteLine(
                    symbol: "cross.case",
                    text: "No feeding while resting in the plant clinic: \(result.plantsResting.listed)."
                )
            }
            if !result.isGardenEmpty && !result.isDataMissing {
                noteLine(
                    symbol: "info.circle",
                    text: "Matched to each plant's documented needs, not a diagnosed deficiency. "
                        + "A soil test shows what is actually short."
                )
            }
        }
    }

    private func noteLine(symbol: String, text: String) -> some View {
        Label {
            Text(text)
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: symbol)
                .foregroundStyle(GardenPalette.inkTertiary)
        }
        .font(.system(size: 13))
        .foregroundStyle(GardenPalette.inkSecondary)
    }
}

// MARK: - Card

/// A recommended recipe, styled like the Explore recipe card: artwork with a Recommended label, then the
/// category, the name, the plants it suits, one short reason and View recipe. Details stay on the recipe screen.
struct FertiliserRecommendedRecipeCard: View {
    let recipe: FertiliserRecipe
    let recommendation: FertiliserRecommendation
    var onOpen: () -> Void

    /// Short safety warnings for recipes whose misuse can harm plants. Shown in place of other precautions.
    private static let criticalWarnings: [FertiliserRecipe.ID: String] = [
        "woodAsh": "Raises soil pH",
        "eggshell": "Raises soil pH"
    ]

    private var plantNames: [String] {
        (recommendation.suitablePlants + recommendation.conditionalPlants).uniquedInOrder()
    }

    private var warning: String? {
        Self.criticalWarnings[recipe.id]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: onOpen) {
                ZStack(alignment: .topLeading) {
                    RecipeBackdrop(tint: recipe.tint)
                    RecipeArtView(art: recipe.art)
                        .padding(.horizontal, 10)
                        .padding(.top, 28)
                        .padding(.bottom, 8)
                    Text("Recommended")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(GardenPalette.forest)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Capsule().fill(GardenPalette.surface))
                        .padding(12)
                }
                .frame(height: 148)
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 6) {
                Button(action: onOpen) {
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
                        Text("\(Text("Suitable for:").bold()) \(plantNames.joined(separator: ", "))")
                            .font(.system(size: 13))
                            .foregroundStyle(GardenPalette.ink)
                            .lineLimit(3)
                            .multilineTextAlignment(.leading)
                        Text(recommendation.reason)
                            .font(.system(size: 13))
                            .foregroundStyle(GardenPalette.inkTertiary)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)

                Spacer(minLength: 8)

                HStack(alignment: .center, spacing: 8) {
                    if let warning {
                        Label(warning, systemImage: "exclamationmark.triangle.fill")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(GardenPalette.careInk)
                            .labelStyle(.titleAndIcon)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                    }
                    Spacer(minLength: 4)
                    Button("View recipe", action: onOpen)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(GardenPalette.surface)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(Capsule().fill(GardenPalette.forest))
                        .buttonStyle(.plain)
                        .fixedSize()
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 12)
            .padding(.bottom, 14)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(GardenPalette.surface)
        }
        .frame(width: 228, height: 350)
        .background(GardenPalette.surface)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(GardenPalette.border, lineWidth: 1)
        )
        .shadow(color: GardenPalette.shadow.opacity(0.08), radius: 10, y: 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilitySummary)
        .accessibilityHint("Opens the recipe.")
    }

    private var accessibilitySummary: String {
        var parts = [
            "Recommended",
            recipe.typeLabel,
            recipe.name,
            "Suitable for \(plantNames.joined(separator: ", "))",
            recommendation.reason
        ]
        if let warning {
            parts.append("Warning: \(warning)")
        }
        return parts.joined(separator: ". ")
    }
}

// MARK: - Avoid list

/// Recipes that have a documented concern for some of the garden's plants.
struct FertiliserAvoidList: View {
    let notes: [FertiliserAvoidNote]
    let store: FertiliserStore

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Not suitable for your plants", systemImage: "hand.raised")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(GardenPalette.careInk)
            ForEach(notes) { note in
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(store.recipe(note.recipeID)?.name ?? note.recipeID) · \(note.plants.listed)")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(GardenPalette.ink)
                    Text(note.reason)
                        .font(.system(size: 13))
                        .foregroundStyle(GardenPalette.inkSecondary)
                }
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityElement(children: .combine)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(GardenPalette.surface))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(GardenPalette.border, lineWidth: 1))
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

#Preview("Recommended") {
    let store = FertiliserStore(batches: [])
    let plants = [
        previewPlant("Tulsi", catalogID: "tulsi", kind: .tulsi),
        previewPlant("Money plant", catalogID: "money", kind: .moneyPlant),
        previewPlant("Aloe vera", catalogID: "aloe", kind: .aloeVera)
    ]
    ScrollView {
        FertiliserRecommendedSection(result: store.recommendations(for: plants), store: store, onOpenRecipe: { _ in })
    }
    .background(GardenPalette.canvas)
}
