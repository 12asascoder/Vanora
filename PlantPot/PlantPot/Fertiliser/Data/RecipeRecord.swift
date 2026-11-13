import Foundation

// MARK: - Evidence

/// How firmly the published sources back a recipe as written.
enum EvidenceLevel: String, Codable, Hashable, Sendable, CaseIterable {
    /// Followed as the cited source describes it.
    case established
    /// Based on a cited source, but scaled down or partly adapted for a home garden.
    case adapted
    /// The method is sound, but evidence that it feeds plants is thin.
    case limited

    var title: String {
        switch self {
        case .established:
            return "Established method"
        case .adapted:
            return "Home-scale adaptation"
        case .limited:
            return "Limited evidence"
        }
    }
}

/// Where a single step comes from.
enum StepBasis: String, Codable, Hashable, Sendable {
    /// Stated in a cited source.
    case source
    /// A cited instruction scaled or adapted for home use.
    case adapted
    /// General good practice that no cited source states.
    case practice
}

/// What the gardener is doing in a step, which picks the garden animation.
enum StepAction: String, Codable, Hashable, Sendable {
    case gather
    case mix
    case rest
    case strain
    case apply
}

/// The illustration a recipe uses, from the Fertiliser art catalogue.
enum RecipeArtKey: String, Codable, Hashable, Sendable {
    case banana
    case eggshell
    case rice
    case onion
    case pile
    case leaves
    case worms
    case wash
}

// MARK: - Parts

/// A publication that recipes cite.
struct RecipeSource: Codable, Hashable, Sendable, Identifiable {
    let id: String
    var organisation: String
    var title: String
    var url: String
    /// The page, section or table the recipes draw on.
    var locator: String
}

/// One ingredient with its exact amount.
struct RecipeIngredient: Codable, Hashable, Sendable {
    var name: String
    var quantity: String
    var alternative: String?
}

/// One step of a recipe, with where the instruction comes from.
struct RecipeRecordStep: Codable, Hashable, Sendable {
    var shortTitle: String
    var title: String
    var duration: String
    var action: StepAction
    var basis: StepBasis
    /// Shown while a timed step runs, such as "Fermenting · 3 days". Nil for hands-on steps.
    var waitLabel: String?
    var dos: [String]
    var donts: [String]
    var why: String
}

/// One line of "how to use it" once the batch is ready.
struct RecipeUsageLine: Codable, Hashable, Sendable {
    var symbol: String
    var text: String
}

/// Which source backs which parts of a recipe.
struct RecipeReference: Codable, Hashable, Sendable {
    var sourceID: RecipeSource.ID
    var supports: String
}

// MARK: - Record

/// A researched recipe, independent of how the app draws it.
struct RecipeRecord: Codable, Hashable, Sendable, Identifiable {
    let id: String
    var category: RecipeCategory
    /// Machine-readable kind, such as "liquidFeed" or "vermicompost".
    var recipeType: String
    var typeLabel: String
    var name: String
    /// Short ingredient line for cards.
    var teaser: String
    /// What the recipe gives, in two or three words.
    var gives: String
    var summary: String
    var difficulty: String
    var prepTime: String
    var readyIn: String
    var output: String
    var environment: String
    var evidence: EvidenceLevel
    var evidenceNote: String
    var purpose: String
    var benefits: [String]
    var suitableFor: [String]
    var notSuitableFor: [String]
    /// Whether this is a complete fertiliser, a supplement, a conditioner or a compost input.
    var role: String
    var ingredients: [RecipeIngredient]
    var equipment: [String]
    var beforeYouStart: [String]
    var steps: [RecipeRecordStep]
    var usage: [RecipeUsageLine]
    var storage: String
    var shelfLife: String
    var safety: [String]
    var warningSigns: [String]
    var references: [RecipeReference]
    var art: RecipeArtKey
    var artLabel: String
}

extension RecipeCategory: Codable {}
