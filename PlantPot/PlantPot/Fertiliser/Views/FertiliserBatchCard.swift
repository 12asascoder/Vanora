import SwiftUI

// MARK: - Batch card

/// A batch in progress: what it is, what to do next, and how far along it is.
struct FertiliserBatchCard: View {
    let recipe: FertiliserRecipe
    let note: String
    let isDue: Bool
    let progress: Double

    /// Completed ÷ total × 100, rounded like the preparation screen's badge.
    private var percent: Int {
        Int((min(max(progress, 0), 1) * 100).rounded())
    }

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RecipeBackdrop(tint: recipe.tint)
                RecipeArtView(art: recipe.art)
                    .padding(-6)
            }
            .frame(width: 52, height: 52)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            VStack(alignment: .leading, spacing: 6) {
                Text(recipe.name)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(GardenPalette.ink)
                Text(note)
                    .font(.system(size: 13))
                    .foregroundStyle(isDue ? GardenPalette.careInk : GardenPalette.inkTertiary)
                Text("\(percent)% completed")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(GardenPalette.forest)
                    .monospacedDigit()
                    .lineLimit(1)
                    .padding(.top, 2)
                FertiliserProgressBar(progress: progress)
            }
        }
        .padding(.vertical, 14)
        .padding(.leading, 14)
        .padding(.trailing, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(GardenPalette.surface))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(GardenPalette.border, lineWidth: 1))
        .accessibilityElement(children: .combine)
        .accessibilityValue("\(percent) percent completed")
    }
}

// MARK: - Previews

#Preview("Batch card") {
    FertiliserBatchCard(
        recipe: PreviewFixtures.recipe,
        note: "Steeping · ready in 3 days",
        isDue: false,
        progress: 0.67
    )
    .padding()
}
