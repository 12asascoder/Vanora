import Foundation
import Observation

/// Researched recipes and the batches in progress. Only recipes from `FertiliserRecipe.all` can be made.
///
/// Finished batches stay in `batches` as history (Previously Made). Deleting removes a batch for good;
/// the recipe itself is never affected.
@Observable
final class FertiliserStore {
    private static let savedRecipesKey = "plantpot.savedRecipes.v1"

    let recipes: [FertiliserRecipe]
    private(set) var batches: [FertiliserBatch] {
        didSet { onChange?() }
    }
    private(set) var savedRecipeIDs: Set<String> {
        didSet {
            UserDefaults.standard.set(Array(savedRecipeIDs), forKey: Self.savedRecipesKey)
        }
    }
    /// Plant research used by the Recommended section.
    let recommendationData: FertiliserRecommendationData
    /// Called after batches change, so the app can save.
    @ObservationIgnored var onChange: (() -> Void)?

    init(
        recipes: [FertiliserRecipe] = FertiliserRecipe.all,
        batches: [FertiliserBatch]? = nil,
        recommendationData: FertiliserRecommendationData = .bundled
    ) {
        self.recipes = recipes
        self.batches = batches ?? Self.sampleBatches()
        let saved = UserDefaults.standard.stringArray(forKey: Self.savedRecipesKey) ?? []
        self.savedRecipeIDs = Set(saved)
        self.recommendationData = recommendationData
    }

    var savedRecipes: [FertiliserRecipe] {
        recipes.filter { savedRecipeIDs.contains($0.id) }
    }

    func isRecipeSaved(_ id: String) -> Bool {
        savedRecipeIDs.contains(id)
    }

    func toggleSavedRecipe(_ id: String) {
        if savedRecipeIDs.contains(id) {
            savedRecipeIDs.remove(id)
        } else {
            savedRecipeIDs.insert(id)
        }
    }

    // MARK: - Lookup

    func recipe(_ id: FertiliserRecipe.ID) -> FertiliserRecipe? {
        recipes.first { $0.id == id }
    }

    func batch(_ id: FertiliserBatch.ID) -> FertiliserBatch? {
        batches.first { $0.id == id }
    }

    func recipes(in category: RecipeCategory?) -> [FertiliserRecipe] {
        guard let category else {
            return recipes
        }
        return recipes.filter { $0.category == category }
    }

    /// Batches still in progress, with their recipe (one per recipe).
    var activeBatches: [FertiliserBatch] {
        var seen: Set<FertiliserRecipe.ID> = []
        return batches.filter { batch in
            guard let recipe = self.recipe(batch.recipeID),
                  batch.currentStep < recipe.steps.count,
                  seen.insert(batch.recipeID).inserted else {
                return false
            }
            return true
        }
    }

    /// Finished batches, most recently completed first. Several batches of one recipe are all kept.
    var completedBatches: [FertiliserBatch] {
        batches.filter(isCompleted).sorted { lhs, rhs in
            (completionDate(of: lhs) ?? .distantPast) > (completionDate(of: rhs) ?? .distantPast)
        }
    }

    func isCompleted(_ batch: FertiliserBatch) -> Bool {
        guard let recipe = self.recipe(batch.recipeID), !recipe.steps.isEmpty else {
            return false
        }
        return batch.currentStep >= recipe.steps.count
    }

    /// When the last step was marked done, if it was recorded.
    func completionDate(of batch: FertiliserBatch) -> Date? {
        guard isCompleted(batch), let recipe = self.recipe(batch.recipeID) else {
            return nil
        }
        return batch.finishedAt[recipe.steps.count - 1] ?? batch.finishedAt.values.max()
    }

    // MARK: - Progress

    /// Steps marked done. Steps are completed in order, so this is the current step, kept within the recipe.
    func completedStepCount(of batch: FertiliserBatch) -> Int {
        min(max(batch.currentStep, 0), totalStepCount(of: batch))
    }

    func totalStepCount(of batch: FertiliserBatch) -> Int {
        recipe(batch.recipeID)?.steps.count ?? 0
    }

    /// Completed steps divided by total steps, from 0 to 1.
    func progress(of batch: FertiliserBatch) -> Double {
        let total = totalStepCount(of: batch)
        guard total > 0 else {
            return 0
        }
        return Double(completedStepCount(of: batch)) / Double(total)
    }

    /// Completed steps ÷ total steps × 100, rounded the same way as the preparation screen's badge.
    func percentComplete(of batch: FertiliserBatch) -> Int {
        Int((progress(of: batch) * 100).rounded())
    }

    /// The next thing to do for a batch, as shown on its card.
    func nextAction(for batch: FertiliserBatch) -> String {
        guard let recipe = self.recipe(batch.recipeID), batch.currentStep < recipe.steps.count else {
            return "Ready to use"
        }
        let step = recipe.steps[batch.currentStep]
        if let wait = step.wait {
            return wait.cardNote ?? wait.remaining
        }
        return step.title
    }

    /// Whether the batch's next step is due now rather than waiting on time.
    func isDue(_ batch: FertiliserBatch) -> Bool {
        nextAction(for: batch).localizedCaseInsensitiveContains("today")
    }

    // MARK: - Recommendations

    /// Recipes suited to these garden plants, based on each species' researched needs.
    func recommendations(for plants: [GardenPlant]) -> FertiliserRecommendationResult {
        FertiliserRecommendationEngine.recommend(for: plants, data: recommendationData, recipes: recipes)
    }

    // MARK: - Intents

    /// Starts a new batch of a tested recipe and returns its id.
    @discardableResult
    func startBatch(of recipe: FertiliserRecipe) -> FertiliserBatch.ID {
        if let existing = activeBatches.first(where: { $0.recipeID == recipe.id }) {
            return existing.id
        }
        let batch = FertiliserBatch(recipeID: recipe.id)
        batches.insert(batch, at: 0)
        return batch.id
    }

    /// Starts a fresh batch of the same recipe at 0%. The earlier batch and its history are left unchanged.
    @discardableResult
    func makeAgain(from batchID: FertiliserBatch.ID) -> FertiliserBatch.ID? {
        guard let batch = self.batch(batchID), let recipe = self.recipe(batch.recipeID) else {
            return nil
        }
        return startBatch(of: recipe)
    }

    /// Removes one batch permanently. Recipes are not affected.
    func deleteBatch(_ batchID: FertiliserBatch.ID) {
        batches.removeAll { $0.id == batchID }
    }

    /// Marks the current step done. Returns true when that finished the whole recipe.
    @discardableResult
    func completeCurrentStep(of batchID: FertiliserBatch.ID, at date: Date = .now) -> Bool {
        guard let index = batches.firstIndex(where: { $0.id == batchID }),
              let recipe = self.recipe(batches[index].recipeID) else {
            return false
        }
        let step = batches[index].currentStep
        guard step < recipe.steps.count else {
            return true
        }
        batches[index].finishedAt[step] = date
        batches[index].currentStep = step + 1
        return step + 1 == recipe.steps.count
    }

    /// Reverts the most recently completed step.
    func undoCurrentStep(of batchID: FertiliserBatch.ID) {
        guard let index = batches.firstIndex(where: { $0.id == batchID }) else {
            return
        }
        let step = batches[index].currentStep
        guard step > 0 else {
            return
        }
        batches[index].finishedAt.removeValue(forKey: step - 1)
        batches[index].currentStep = step - 1
    }

    func removeAllBatches() {
        batches.removeAll()
    }

    // MARK: - Samples

    private static func sampleBatches() -> [FertiliserBatch] {
        [
            FertiliserBatch(
                recipeID: "compost",
                currentStep: 4,
                finishedAt: finishedDates(count: 4, everyDays: 7)
            ),
            FertiliserBatch(
                recipeID: "vermi",
                currentStep: 3,
                finishedAt: finishedDates(count: 3, everyDays: 5)
            )
        ]
    }

    private static func finishedDates(count: Int, everyDays: Double) -> [Int: Date] {
        var dates: [Int: Date] = [:]
        for step in 0..<count {
            dates[step] = Date.now.addingTimeInterval(-86_400 * everyDays * Double(count - step))
        }
        return dates
    }
}
