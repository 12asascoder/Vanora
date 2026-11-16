import Foundation
import Observation

/// Researched recipes and the batches in progress. Only recipes from `FertiliserRecipe.all` can be made.
@Observable
final class FertiliserStore {
    let recipes: [FertiliserRecipe]
    private(set) var batches: [FertiliserBatch] {
        didSet { onChange?() }
    }
    /// Called after batches change, so the app can save.
    @ObservationIgnored var onChange: (() -> Void)?

    init(recipes: [FertiliserRecipe] = FertiliserRecipe.all, batches: [FertiliserBatch]? = nil) {
        self.recipes = recipes
        self.batches = batches ?? Self.sampleBatches()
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

    /// Batches still in progress, with their recipe.
    var activeBatches: [FertiliserBatch] {
        batches.filter { batch in
            guard let recipe = self.recipe(batch.recipeID) else {
                return false
            }
            return batch.currentStep < recipe.steps.count
        }
    }

    // MARK: - Progress

    func progress(of batch: FertiliserBatch) -> Double {
        guard let recipe = self.recipe(batch.recipeID), !recipe.steps.isEmpty else {
            return 0
        }
        return Double(batch.currentStep) / Double(recipe.steps.count)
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

    // MARK: - Intents

    /// Starts a new batch of a tested recipe and returns its id.
    @discardableResult
    func startBatch(of recipe: FertiliserRecipe) -> FertiliserBatch.ID {
        let batch = FertiliserBatch(recipeID: recipe.id)
        batches.insert(batch, at: 0)
        return batch.id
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
