import SwiftUI

// MARK: - Fertiliser home

/// The compost corner: batches in progress (when there are any), one recipe section that switches between
/// Recommended and Explore Recipes, and finished batches (when there are any).
struct FertiliserHomeView: View {
    let store: FertiliserStore
    @Binding var path: [FertiliserRoute]
    /// Space kept free at the bottom for the tab bar.
    var bottomClearance: CGFloat = 110
    /// The plants in My Garden, for the Recommended list.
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
            VStack(alignment: .leading, spacing: 28) {
                if !store.activeBatches.isEmpty {
                    activeBatches
                        .transition(.opacity)
                }
                FertiliserRecipesSection(
                    store: store,
                    gardenPlants: gardenPlants,
                    onOpenRecipe: { path.append(.recipe($0)) }
                )
                if !store.completedBatches.isEmpty {
                    FertiliserPreviouslyMadeSection(store: store) { batchID in
                        if let newBatchID = store.makeAgain(from: batchID) {
                            path.append(.preparation(newBatchID))
                        }
                    }
                    .transition(.opacity)
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.85), value: store.activeBatches.count)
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

    /// Batches in progress, each with its name and percentage. Shown only while there is at least one.
    private var activeBatches: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Active batches")
                .font(GardenFont.rounded(19))
                .foregroundStyle(GardenPalette.ink)
                .accessibilityAddTraits(.isHeader)
                .padding(.horizontal, 20)
            ForEach(store.activeBatches) { batch in
                if let recipe = store.recipe(batch.recipeID) {
                    activeBatchCard(batch: batch, recipe: recipe)
                }
            }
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
