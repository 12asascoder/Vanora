import Foundation

// MARK: - Fertiliser previews

/// Sample data for Fertiliser `#Preview` blocks only.
enum PreviewFixtures {
    static let recipe = FertiliserRecipe.named("eggshell") ?? FertiliserRecipe.all[0]

    static var waitingStep: RecipeStep {
        FertiliserRecipe.all.flatMap(\.steps).first { $0.wait != nil } ?? recipe.steps[0]
    }
}
