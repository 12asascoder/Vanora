import Foundation

// MARK: - Category

/// The three kinds of recipe in Explore.
enum RecipeCategory: String, CaseIterable, Identifiable, Sendable {
    case fertiliser
    case compost
    case vermicompost

    var id: String { rawValue }

    var title: String {
        switch self {
        case .fertiliser:
            return "Fertilisers"
        case .compost:
            return "Compost"
        case .vermicompost:
            return "Vermicompost"
        }
    }
}

// MARK: - Art

/// How a recipe is illustrated on its cards and header.
enum RecipeArt: Hashable, Sendable {
    /// A labelled jar of finished feed with the main ingredient floating beside it.
    case jar(asset: String, label: String, ingredient: String, pairs: Bool)
    /// A single illustration such as a compost pile or a worm bin.
    case scene(asset: String)
}

/// Where the batch is mixed in the garden's compost corner.
enum StationSpot: Sendable {
    case bucket
    case bin

    /// The mixing point in garden scene units.
    var point: ScenePoint {
        switch self {
        case .bucket:
            return ScenePoint(xUnits: 73, yUnits: 136)
        case .bin:
            return ScenePoint(xUnits: 85, yUnits: 127)
        }
    }
}

// MARK: - Steps

/// What the garden illustration shows while a step is in progress.
enum PrepEffect: Sendable {
    /// The gardener tosses scraps into the mix.
    case toss
    /// The mix bubbles while the gardener tends it.
    case stir
    /// Steam rises while the batch rests.
    case wait
    /// Liquid drips through the strainer.
    case strain
    /// Sparkles as the feed reaches the plants.
    case feed
}

/// A step that runs over time, such as steeping or weekly turning.
struct RecipeWait: Hashable, Sendable {
    var remaining: String
    /// How far through the wait the batch is, from 0 to 1.
    var progress: Double
    /// Shorter wording for the batch card on Fertiliser home, when it differs.
    var cardNote: String?
}

/// One step of a recipe, with exactly what to do and what to avoid.
struct RecipeStep: Identifiable, Hashable, Sendable {
    var id: String { title }
    /// One-word label for the step tracker.
    var shortTitle: String
    var title: String
    var duration: String
    var effect: PrepEffect
    var wait: RecipeWait?
    var dos: [String]
    var donts: [String]
    var why: String
}

/// One line of "how to use it" once the batch is ready.
struct RecipeUsage: Hashable, Sendable {
    var symbol: String
    var text: String
}

// MARK: - Recipe

/// A researched recipe. Every recipe uses a fixed, known list of ingredients and cites its sources.
struct FertiliserRecipe: Identifiable, Hashable, Sendable {
    let id: String
    var category: RecipeCategory
    var typeLabel: String
    var name: String
    var art: RecipeArt
    var readyIn: String
    var effort: String
    var gives: String
    /// Header colour, top-left of a soft gradient into the canvas colour.
    var tint: UInt32
    var spot: StationSpot
    var notes: [String]
    var needs: [String]
    var steps: [RecipeStep]
    var readyNote: String
    var usage: [RecipeUsage]
    /// Short ingredient line for home explore cards.
    var teaser = ""
    /// What the recipe is, what it suits and what it doesn’t.
    var details: [String] = []
    /// Every ingredient with its exact amount.
    var amounts: [String] = []
    /// Precautions and warning signs.
    var safety: [String] = []
    /// How firmly the sources back the recipe.
    var evidence = ""
    /// The publications the recipe is based on.
    var sources: [RecipeSourceLine] = []

    var summary: String { "\(readyIn) · \(steps.count) steps · \(effort)" }

    /// Short ingredient line for home explore cards.
    var cardTeaser: String {
        teaser.isEmpty ? needs.prefix(3).joined(separator: ", ") : teaser
    }

    /// Difficulty chip on home explore cards.
    var difficultyLabel: String {
        switch effort.lowercased() {
        case "easy", "easiest":
            return "Beginner"
        case "medium":
            return "Intermediate"
        default:
            return effort
        }
    }
}

/// A cited publication, as listed on the recipe screen.
struct RecipeSourceLine: Hashable, Sendable {
    var title: String
    var organisation: String
    var url: URL?
    /// The parts of the recipe this source backs.
    var supports: String
}

// MARK: - Batch

/// A recipe the user is making right now.
struct FertiliserBatch: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    let recipeID: FertiliserRecipe.ID
    /// Index of the step being worked on. Equal to the step count once everything is done.
    var currentStep: Int
    /// When each finished step was marked done, by step index.
    var finishedAt: [Int: Date]

    init(recipeID: FertiliserRecipe.ID, currentStep: Int = 0, finishedAt: [Int: Date] = [:]) {
        self.id = UUID()
        self.recipeID = recipeID
        self.currentStep = currentStep
        self.finishedAt = finishedAt
    }
}

// MARK: - Navigation

/// Screens pushed inside the Fertiliser tab.
enum FertiliserRoute: Hashable {
    case explore
    case recipe(FertiliserRecipe.ID)
    case preparation(FertiliserBatch.ID)
    case ready(FertiliserRecipe.ID)
}
