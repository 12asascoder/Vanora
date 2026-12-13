import SwiftUI

// MARK: - Previously made

/// Finished batches, most recent first. Make Again starts a new batch and leaves the finished one as it is.
struct FertiliserPreviouslyMadeSection: View {
    let store: FertiliserStore
    var onMakeAgain: (FertiliserBatch.ID) -> Void

    /// How many finished batches show before "Show all".
    var collapsedLimit = 5

    @State var isShowingAll = false

    var body: some View {
        let completed = store.completedBatches
        VStack(alignment: .leading, spacing: 14) {
            Text("Previously Made")
                .font(GardenFont.rounded(19))
                .foregroundStyle(GardenPalette.ink)
                .accessibilityAddTraits(.isHeader)
            if completed.isEmpty {
                SetupNotice(
                    symbol: "checkmark.seal",
                    text: Text("\(Text("Nothing finished yet. ").bold())Completed batches will be kept here.")
                )
            }
            ForEach(isShowingAll ? completed : Array(completed.prefix(collapsedLimit))) { batch in
                if let recipe = store.recipe(batch.recipeID) {
                    FertiliserPreviouslyMadeCard(recipe: recipe, completedOn: store.completionDate(of: batch)) {
                        onMakeAgain(batch.id)
                    }
                }
            }
            if completed.count > collapsedLimit {
                Button(isShowingAll ? "Show fewer" : "Show all \(completed.count)") {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                        isShowingAll.toggle()
                    }
                }
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(GardenPalette.forest)
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 20)
    }
}

/// A finished batch: what it was, when it was finished, and Make Again.
struct FertiliserPreviouslyMadeCard: View {
    let recipe: FertiliserRecipe
    let completedOn: Date?
    var onMakeAgain: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RecipeBackdrop(tint: recipe.tint)
                RecipeArtView(art: recipe.art)
                    .padding(-6)
            }
            .frame(width: 52, height: 52)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            VStack(alignment: .leading, spacing: 4) {
                Text(recipe.name)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(GardenPalette.ink)
                    .lineLimit(2)
                Label(statusLine, systemImage: "checkmark.circle.fill")
                    .font(.system(size: 13))
                    .foregroundStyle(GardenPalette.forest)
                    .labelStyle(.titleAndIcon)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button("Make Again", action: onMakeAgain)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(GardenPalette.surface)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Capsule().fill(GardenPalette.forest))
                .buttonStyle(.plain)
                .fixedSize()
                .accessibilityHint("Starts a new batch of this recipe at 0%. This one stays in your history.")
        }
        .padding(.vertical, 14)
        .padding(.leading, 14)
        .padding(.trailing, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(GardenPalette.surface))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(GardenPalette.border, lineWidth: 1))
        .accessibilityElement(children: .contain)
    }

    private var statusLine: String {
        guard let completedOn else {
            return "Completed"
        }
        return "Completed \(completedOn.formatted(.dateTime.day().month(.abbreviated).year()))"
    }
}

// MARK: - Previews

#Preview("Previously made card") {
    FertiliserPreviouslyMadeCard(recipe: PreviewFixtures.recipe, completedOn: .now, onMakeAgain: {})
        .padding()
        .background(GardenPalette.canvas)
}
