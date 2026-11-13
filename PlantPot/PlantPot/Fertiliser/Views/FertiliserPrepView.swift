import SwiftUI

// MARK: - Guided preparation

/// Step-by-step making of a batch. Every step is listed in the tracker at the top, finished
/// steps stay tappable so you can look back at them, and the garden shows the batch mixing.
struct FertiliserPrepView: View {
    let store: FertiliserStore
    let batchID: FertiliserBatch.ID
    @Binding var path: [FertiliserRoute]

    /// The step being looked at. `nil` follows the current step.
    @State private var viewedStep: Int?

    var body: some View {
        if let batch = store.batch(batchID), let recipe = store.recipe(batch.recipeID) {
            screen(batch: batch, recipe: recipe)
        } else {
            Color.clear
                .toolbar(.hidden, for: .navigationBar)
                .onAppear { path.removeAll() }
        }
    }

    private func screen(batch: FertiliserBatch, recipe: FertiliserRecipe) -> some View {
        let current = min(batch.currentStep, recipe.steps.count - 1)
        let shown = min(viewedStep ?? current, current)
        return ZStack(alignment: .top) {
            PrepHero(recipe: recipe, step: recipe.steps[shown], progress: store.progress(of: batch))
            sheet(batch: batch, recipe: recipe, current: current, shown: shown)
                .padding(.top, 256)
                .ignoresSafeArea(edges: .top)
            FertiliserTopBar(onBack: goBack) {
                Text(recipe.name)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(GardenPalette.ink)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(GardenPalette.surface.opacity(0.95)))
            } trailing: {
                GardenCircleButton(systemImage: "bell", isFilled: false, label: "Save and leave", action: saveAndLeave)
            }
        }
        .background(GardenPalette.canvas.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    private func sheet(batch: FertiliserBatch, recipe: FertiliserRecipe, current: Int, shown: Int) -> some View {
        let step = recipe.steps[shown]
        let isReviewing = shown < batch.currentStep
        return VStack(spacing: 0) {
            PrepStepTracker(steps: recipe.steps, current: batch.currentStep, viewed: shown) { index in
                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                    viewedStep = index == current ? nil : index
                }
            }
            .padding(.top, 22)
            .padding(.horizontal, 16)
            .padding(.bottom, 18)
            Divider()
                .overlay(GardenPalette.border)
            ScrollView {
                PrepStepDetail(
                    step: step,
                    number: shown + 1,
                    total: recipe.steps.count,
                    finishedNote: isReviewing ? finishedNote(batch.finishedAt[shown]) : nil
                )
                .id(shown)
                .transition(.opacity.combined(with: .move(edge: .trailing)))
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 24)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                actionBar(batch: batch, recipe: recipe, isReviewing: isReviewing, current: current)
            }
        }
        .fertiliserSheet()
    }

    private func actionBar(
        batch: FertiliserBatch,
        recipe: FertiliserRecipe,
        isReviewing: Bool,
        current: Int
    ) -> some View {
        FertiliserActionBar {
            if isReviewing && batch.currentStep < recipe.steps.count {
                Button("Back to step \(current + 1)") {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                        viewedStep = nil
                    }
                }
                .buttonStyle(FertiliserPrimaryButtonStyle(isProminent: false))
            } else if batch.currentStep >= recipe.steps.count {
                Button("How to use it") {
                    path.append(.ready(recipe.id))
                }
                .buttonStyle(FertiliserPrimaryButtonStyle())
            } else {
                Button("Mark as done") {
                    markDone(recipe: recipe)
                }
                .buttonStyle(FertiliserPrimaryButtonStyle())
            }
        }
    }

    // MARK: - Intents

    private func markDone(recipe: FertiliserRecipe) {
        let finished = withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
            viewedStep = nil
            return store.completeCurrentStep(of: batchID)
        }
        if finished {
            path.removeLast()
            path.append(.ready(recipe.id))
        }
    }

    private func goBack() {
        path.removeLast()
    }

    private func saveAndLeave() {
        path.removeAll()
    }

    /// "Done today, 9:20 am" for a finished step.
    private func finishedNote(_ date: Date?) -> String {
        guard let date else {
            return "Done"
        }
        let time = date.formatted(date: .omitted, time: .shortened).lowercased()
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "Done today, \(time)"
        }
        if calendar.isDateInYesterday(date) {
            return "Done yesterday, \(time)"
        }
        return "Done \(date.formatted(.dateTime.day().month(.abbreviated))), \(time)"
    }
}

// MARK: - Hero

/// The compost corner zoomed in on where this batch is mixing, acting out the current step.
struct PrepHero: View {
    let recipe: FertiliserRecipe
    let step: RecipeStep
    let progress: Double

    var body: some View {
        GeometryReader { proxy in
            let spot = recipe.spot.point
            let viewport = GardenViewport(
                size: CGSize(width: proxy.size.width, height: 290),
                focus: ScenePoint(xUnits: spot.xUnits - 1, yUnits: spot.yUnits - 7),
                referenceUnit: 11
            )
            ZStack(alignment: .topLeading) {
                GardenSkyBackdrop()
                GardenSceneView(viewport: viewport, layers: GardenSceneLayers(gardener: false)) { drawn, time in
                    StationStepExtras(viewport: drawn, time: time, effect: step.effect, spot: recipe.spot)
                    let anchor = drawn.worldPoint(spot)
                    MixBadgeWithPointer(progress: progress)
                        .gardenPinned(topCenter: CGPoint(x: anchor.x, y: anchor.y - 112 / drawn.magnification))
                }
                .allowsHitTesting(false)
            }
        }
        .frame(height: 290)
        .clipped()
        .ignoresSafeArea(edges: .top)
        .accessibilityHidden(true)
    }
}

/// The mixing badge with a short line pointing down at the batch.
struct MixBadgeWithPointer: View {
    let progress: Double

    var body: some View {
        VStack(spacing: 0) {
            MixBadge(
                progress: progress,
                label: progress <= 0 ? "Not started" : "Mixing · \(Int((progress * 100).rounded()))%"
            )
            LinearGradient(
                colors: [GardenPalette.surface, GardenPalette.surface.opacity(0)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(width: 2, height: 22)
        }
    }
}

// MARK: - Previews

#Preview("Preparation") {
    @Previewable @State var store = FertiliserStore()
    @Previewable @State var path: [FertiliserRoute] = []
    NavigationStack {
        if let batch = store.activeBatches.first {
            FertiliserPrepView(store: store, batchID: batch.id, path: $path)
        }
    }
}

#Preview("Hero") {
    PrepHero(recipe: PreviewFixtures.recipe, step: PreviewFixtures.recipe.steps[0], progress: 0.4)
}

#Preview("Badge with pointer") {
    MixBadgeWithPointer(progress: 0.4)
        .padding()
}
