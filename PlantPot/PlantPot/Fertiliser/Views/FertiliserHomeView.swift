import SwiftUI

// MARK: - Fertiliser home

/// The compost corner: live batches, recipes matched to My Garden, recipes to explore and finished batches.
struct FertiliserHomeView: View {
    let store: FertiliserStore
    @Binding var path: [FertiliserRoute]
    /// Space kept free at the bottom for the tab bar.
    var bottomClearance: CGFloat = 110
    /// The plants in My Garden, for the Recommended section.
    var gardenPlants: [GardenPlant] = []

    /// The active batch waiting for delete confirmation.
    @State var pendingDeletion: FertiliserBatch.ID?
    @State var isConfirmingDelete = false

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .topLeading) {
                FertiliserHomeHero(
                    width: proxy.size.width,
                    batchCount: store.activeBatches.count,
                    batchProgress: averageBatchProgress
                )
                Text("Fertiliser")
                    .font(GardenFont.rounded(28))
                    .foregroundStyle(GardenPalette.ink)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.leading, 20)
                    .padding(.top, 64)
                sheet
                    .padding(.top, 252)
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
        }
        .ignoresSafeArea()
        .background(GardenPalette.canvas)
        .toolbar(.hidden, for: .navigationBar)
    }

    private var sheet: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Active batches")
                    .font(GardenFont.rounded(19))
                    .foregroundStyle(GardenPalette.ink)
                    .padding(.horizontal, 20)
                if store.activeBatches.isEmpty {
                    SetupNotice(
                        symbol: "leaf.arrow.triangle.circlepath",
                        text: Text("\(Text("No batches yet. ").bold())Pick a tested recipe below to start your first.")
                    )
                    .padding(.horizontal, 20)
                }
                ForEach(store.activeBatches) { batch in
                    if let recipe = store.recipe(batch.recipeID) {
                        activeBatchCard(batch: batch, recipe: recipe)
                    }
                }
                FertiliserRecommendedSection(
                    result: store.recommendations(for: gardenPlants),
                    store: store,
                    onOpenRecipe: { path.append(.recipe($0)) }
                )
                .padding(.top, 14)
                exploreHeader
                    .padding(.top, 14)
                recipeRow
                FertiliserPreviouslyMadeSection(store: store) { batchID in
                    if let newBatchID = store.makeAgain(from: batchID) {
                        path.append(.preparation(newBatchID))
                    }
                }
                .padding(.top, 14)
            }
            .padding(.top, 28)
            .padding(.bottom, bottomClearance)
        }
        .fertiliserSheet()
        .confirmationDialog(
            "Delete this batch?",
            isPresented: $isConfirmingDelete,
            titleVisibility: .visible,
            presenting: pendingDeletion
        ) { batchID in
            Button("Delete batch", role: .destructive) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                    store.deleteBatch(batchID)
                }
                pendingDeletion = nil
            }
            Button("Keep it", role: .cancel) {
                pendingDeletion = nil
            }
        } message: { _ in
            Text("Its progress will be removed. The recipe stays in Explore.")
        }
    }

    /// An active batch: opens its preparation, and long-press offers Delete.
    private func activeBatchCard(batch: FertiliserBatch, recipe: FertiliserRecipe) -> some View {
        NavigationLink(value: FertiliserRoute.preparation(batch.id)) {
            FertiliserBatchCard(
                recipe: recipe,
                note: store.nextAction(for: batch),
                isDue: store.isDue(batch),
                progress: store.progress(of: batch)
            )
        }
        .buttonStyle(GardenPressStyle())
        .contextMenu {
            Button(role: .destructive) {
                confirmDelete(batch.id)
            } label: {
                Label("Delete batch", systemImage: "trash")
            }
        }
        .accessibilityAction(named: "Delete batch") {
            confirmDelete(batch.id)
        }
        .padding(.horizontal, 20)
    }

    private var averageBatchProgress: Double {
        let batches = store.activeBatches
        guard !batches.isEmpty else { return 0 }
        let total = batches.reduce(0.0) { sum, batch in
            let stepCount = store.recipe(batch.recipeID)?.steps.count ?? 1
            return sum + Double(batch.currentStep) / Double(max(stepCount, 1))
        }
        return total / Double(batches.count)
    }

    private func confirmDelete(_ batchID: FertiliserBatch.ID) {
        pendingDeletion = batchID
        isConfirmingDelete = true
    }

    private var exploreHeader: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("Explore recipes")
                .font(GardenFont.rounded(19))
                .foregroundStyle(GardenPalette.ink)
            Spacer()
            NavigationLink(value: FertiliserRoute.explore) {
                HStack(spacing: 2) {
                    Text("See all")
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                }
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(GardenPalette.forest)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
    }

    private var recipeRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: 14) {
                ForEach(featuredRecipes) { recipe in
                    FertiliserExploreRecipeCard(
                        recipe: recipe,
                        onOpen: { path.append(.recipe(recipe.id)) },
                        onStart: {
                            let batchID = store.startBatch(of: recipe)
                            path.append(.preparation(batchID))
                        }
                    )
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 2)
        }
    }

    /// Home strip leads with kitchen compost to match the explore card design.
    private var featuredRecipes: [FertiliserRecipe] {
        let preferred = ["compost", "banana", "vermi", "eggshell", "leaf", "onion"]
        let picked = preferred.compactMap { id in store.recipes.first { $0.id == id } }
        return picked.isEmpty ? Array(store.recipes.prefix(6)) : picked
    }
}

// MARK: - Hero

/// The compost corner up close: the gardener tossing scraps in while the batches mix.
struct FertiliserHomeHero: View {
    let width: CGFloat
    let batchCount: Int
    var batchProgress: Double = 0

    var body: some View {
        let viewport = GardenViewport(
            size: CGSize(width: width, height: 290),
            focus: ScenePoint(xUnits: 78, yUnits: 128),
            referenceUnit: 9.5
        )
        ZStack(alignment: .topLeading) {
            GardenSkyBackdrop()
            GardenSceneView(viewport: viewport, layers: GardenSceneLayers(gardener: false)) { drawn, time in
                GardenGardenerView(
                    viewport: drawn,
                    time: time,
                    asset: "garden-gardener-basket",
                    origin: ScenePoint(xUnits: 59.5, yUnits: 127.6)
                )
                TossedScraps(viewport: drawn, time: time, origin: ScenePoint(xUnits: 66.6, yUnits: 133.2))
                if batchCount > 0 {
                    MixBadge(
                        progress: batchProgress,
                        label: batchCount == 1 ? "1 batch" : "\(batchCount) batches",
                        diameter: drawn.length(5.2) * drawn.magnification
                    )
                    .gardenPinned(topCenter: drawn.worldPoint(ScenePoint(xUnits: 85, yUnits: 116)))
                }
            }
            .allowsHitTesting(false)
            RadialGradient(
                gradient: Gradient(colors: [GardenPalette.skyTop.opacity(0.97), GardenPalette.skyTop.opacity(0)]),
                center: .topLeading,
                startRadius: 60,
                endRadius: 230
            )
            .frame(width: 260, height: 140)
        }
        .frame(width: width, height: 290)
        .clipped()
        .accessibilityHidden(true)
    }
}

// MARK: - Cards

/// Thin rounded progress bar.
struct FertiliserProgressBar: View {
    let progress: Double

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(GardenPalette.sunken)
                Capsule()
                    .fill(GardenPalette.forest)
                    .frame(width: proxy.size.width * max(0, min(progress, 1)))
            }
        }
        .frame(height: 8)
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: progress)
    }
}

/// Explore recipe card on Fertiliser home: art, difficulty, teaser, time and Start.
struct FertiliserExploreRecipeCard: View {
    let recipe: FertiliserRecipe
    var onOpen: () -> Void
    var onStart: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: onOpen) {
                ZStack(alignment: .topLeading) {
                    RecipeBackdrop(tint: recipe.tint)
                    RecipeArtView(art: recipe.art)
                        .padding(.horizontal, 10)
                        .padding(.top, 28)
                        .padding(.bottom, 8)
                    Text(recipe.difficultyLabel)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(GardenPalette.ink)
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
                        Text(recipe.name)
                            .font(GardenFont.rounded(17))
                            .foregroundStyle(GardenPalette.ink)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                        Text(recipe.cardTeaser)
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
                    Label(recipe.readyIn, systemImage: "clock")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(GardenPalette.inkSecondary)
                        .labelStyle(.titleAndIcon)
                        .lineLimit(1)
                    Spacer(minLength: 4)
                    Button("Start", action: onStart)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(GardenPalette.surface)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(GardenPalette.forest))
                        .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 12)
            .padding(.bottom, 14)
            .frame(maxWidth: .infinity, minHeight: 118, alignment: .topLeading)
            .background(GardenPalette.surface)
        }
        .frame(width: 196, height: 278)
        .background(GardenPalette.surface)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(GardenPalette.border, lineWidth: 1)
        )
        .shadow(color: GardenPalette.shadow.opacity(0.08), radius: 10, y: 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(recipe.name), \(recipe.difficultyLabel), ready in \(recipe.readyIn)")
        .accessibilityHint("Opens the recipe. Start begins a batch.")
    }
}

// MARK: - Previews

#Preview("Fertiliser home") {
    @Previewable @State var path: [FertiliserRoute] = []
    NavigationStack {
        FertiliserHomeView(store: FertiliserStore(), path: $path)
    }
}

#Preview("Hero") {
    FertiliserHomeHero(width: 390, batchCount: 2)
}

#Preview("Progress bar") {
    FertiliserProgressBar(progress: 0.7)
        .padding()
}

#Preview("Explore recipe card") {
    FertiliserExploreRecipeCard(recipe: PreviewFixtures.recipe, onOpen: {}, onStart: {})
        .padding()
}
