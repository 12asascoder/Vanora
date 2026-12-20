import SwiftUI

// MARK: - Recipe

/// Everything to know before starting: notes, what you'll need, every step up front, safety and sources.
struct FertiliserRecipeView: View {
    let recipe: FertiliserRecipe
    let store: FertiliserStore
    @Binding var path: [FertiliserRoute]

    private var isSaved: Bool { store.isRecipeSaved(recipe.id) }

    var body: some View {
        ZStack(alignment: .top) {
            hero
            content
                .padding(.top, 270)
                .ignoresSafeArea(edges: .top)
            VStack(spacing: 0) {
                FertiliserTopBar(onBack: goBack) {
                    EmptyView()
                } trailing: {
                    GardenCircleButton(
                        systemImage: isSaved ? "bookmark.fill" : "bookmark",
                        isFilled: false,
                        label: isSaved ? "Remove from wishlist" : "Add to wishlist",
                        action: toggleSaved
                    )
                }
                Spacer(minLength: 0)
            }
        }
        .background(GardenPalette.canvas.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) {
            FertiliserActionBar {
                Button("Start making", action: startMaking)
                    .buttonStyle(FertiliserPrimaryButtonStyle())
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var hero: some View {
        ZStack(alignment: .top) {
            RecipeBackdrop(tint: recipe.tint)
            RecipeArtView(art: recipe.art)
                .padding(.top, 96)
                .padding(.bottom, 30)
        }
        .frame(height: 300)
        .ignoresSafeArea(edges: .top)
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(recipe.typeLabel)
                        .gardenEyebrow()
                    Text(recipe.name)
                        .font(GardenFont.rounded(28))
                        .foregroundStyle(GardenPalette.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(recipe.summary)
                        .font(.system(size: 15))
                        .foregroundStyle(GardenPalette.inkSecondary)
                        .padding(.top, 4)
                }
                section(title: "Before you start") {
                    RecipeNotesCard(notes: recipe.notes)
                }
                if !recipe.details.isEmpty {
                    section(title: "Is it right for you?") {
                        RecipeNotesCard(notes: recipe.details)
                    }
                }
                section(title: "You’ll need") {
                    GardenFlowLayout(spacing: 8) {
                        ForEach(recipe.needs, id: \.self) { item in
                            Text(item)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(GardenPalette.ink)
                                .padding(.horizontal, 16)
                                .frame(height: 36)
                                .background(Capsule().fill(GardenPalette.surface))
                                .overlay(Capsule().stroke(GardenPalette.borderStrong, lineWidth: 1))
                        }
                    }
                }
                if !recipe.amounts.isEmpty {
                    section(title: "Exact amounts") {
                        RecipeNotesCard(notes: recipe.amounts)
                    }
                }
                section(title: "Steps") {
                    RecipeStepList(steps: recipe.steps)
                }
                researchSections
            }
            .padding(.horizontal, 24)
            .padding(.top, 28)
            .padding(.bottom, 32)
        }
        .fertiliserSheet()
    }

    /// Safety and the sources behind the recipe, shown after the steps.
    @ViewBuilder private var researchSections: some View {
        if !recipe.safety.isEmpty {
            section(title: "Safety") {
                RecipeNotesCard(notes: recipe.safety)
            }
        }
        if !recipe.sources.isEmpty {
            section(title: "Evidence and sources") {
                RecipeSourcesCard(evidence: recipe.evidence, sources: recipe.sources)
            }
        }
    }

    private func section<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(GardenFont.rounded(19))
                .foregroundStyle(GardenPalette.ink)
            content()
        }
    }

    // MARK: - Intents

    private func goBack() {
        path.removeLast()
    }

    private func toggleSaved() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            store.toggleSavedRecipe(recipe.id)
        }
    }

    private func startMaking() {
        let batchID = store.startBatch(of: recipe)
        path.append(.preparation(batchID))
    }
}

// MARK: - Parts

/// The warm "Before you start" box.
struct RecipeNotesCard: View {
    let notes: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(notes, id: \.self) { note in
                HStack(alignment: .top, spacing: 10) {
                    Circle()
                        .fill(GardenPalette.wood)
                        .frame(width: 6, height: 6)
                        .padding(.top, 8)
                    Text(note)
                        .font(.system(size: 15))
                        .foregroundStyle(GardenPalette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(GardenPalette.sunSoft))
    }
}

/// How firmly the research backs a recipe, and each cited publication with what it supports.
struct RecipeSourcesCard: View {
    let evidence: String
    let sources: [RecipeSourceLine]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if !evidence.isEmpty {
                Text(evidence)
                    .font(.system(size: 15))
                    .foregroundStyle(GardenPalette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ForEach(sources, id: \.self) { source in
                VStack(alignment: .leading, spacing: 4) {
                    if let url = source.url {
                        Link(source.title, destination: url)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(GardenPalette.forest)
                            .multilineTextAlignment(.leading)
                    } else {
                        Text(source.title)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(GardenPalette.ink)
                    }
                    Text(source.organisation)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(GardenPalette.inkSecondary)
                    Text("Supports: \(source.supports)")
                        .font(.system(size: 13))
                        .foregroundStyle(GardenPalette.inkTertiary)
                }
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityElement(children: .combine)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(GardenPalette.surface))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(GardenPalette.borderStrong, lineWidth: 1)
        )
    }
}

/// Every step listed up front, numbered, with how long each takes.
struct RecipeStepList: View {
    let steps: [RecipeStep]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(Array(steps.enumerated()), id: \.element.id) { index, step in
                HStack(spacing: 14) {
                    Text("\(index + 1)")
                        .font(.system(size: 14, weight: .heavy))
                        .foregroundStyle(GardenPalette.forest)
                        .frame(width: 30, height: 30)
                        .background(Circle().fill(GardenPalette.sageSoft))
                    Text(step.title)
                        .font(.system(size: 15))
                        .foregroundStyle(GardenPalette.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(step.duration)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(GardenPalette.inkTertiary)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}

// MARK: - Previews

#Preview("Recipe") {
    @Previewable @State var path: [FertiliserRoute] = []
    NavigationStack {
        FertiliserRecipeView(recipe: PreviewFixtures.recipe, store: FertiliserStore(), path: $path)
    }
}

#Preview("Notes card") {
    RecipeNotesCard(notes: PreviewFixtures.recipe.notes)
        .padding()
}

#Preview("Step list") {
    ScrollView {
        RecipeStepList(steps: PreviewFixtures.recipe.steps)
            .padding()
    }
}

#Preview("Sources card") {
    ScrollView {
        RecipeSourcesCard(evidence: PreviewFixtures.recipe.evidence, sources: PreviewFixtures.recipe.sources)
            .padding()
    }
}
