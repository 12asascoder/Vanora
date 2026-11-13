import Foundation

// MARK: - Art

extension RecipeRecord {
    /// The existing jar or scene illustration for this recipe.
    var appArt: RecipeArt {
        switch art {
        case .banana:
            return .jar(asset: "jar-banana", label: artLabel, ingredient: "ingredient-banana", pairs: true)
        case .eggshell:
            return .jar(asset: "jar-eggshell", label: artLabel, ingredient: "ingredient-eggshell", pairs: true)
        case .rice:
            return .jar(asset: "jar-rice", label: artLabel, ingredient: "ingredient-rice", pairs: false)
        case .onion:
            return .jar(asset: "jar-onion", label: artLabel, ingredient: "ingredient-onion", pairs: true)
        case .pile:
            return .scene(asset: "art-pile")
        case .leaves:
            return .scene(asset: "art-leaves")
        case .worms:
            return .scene(asset: "art-worms")
        case .wash:
            return .scene(asset: "art-wash")
        }
    }

    /// Header colour, matching the tints the original recipes used for the same art.
    var tint: UInt32 {
        switch art {
        case .banana:
            return 0xF7E9BF
        case .eggshell, .leaves:
            return 0xF3E3C9
        case .rice, .wash:
            return 0xE3ECD9
        case .onion:
            return 0xFBE3D3
        case .pile:
            return 0xE7D3B5
        case .worms:
            return 0xDCEAF2
        }
    }
}

// MARK: - Steps

extension StepAction {
    /// What the garden illustration shows during the step.
    var effect: PrepEffect {
        switch self {
        case .gather:
            return .toss
        case .mix:
            return .stir
        case .rest:
            return .wait
        case .strain:
            return .strain
        case .apply:
            return .feed
        }
    }
}

extension StepBasis {
    /// Added after a step’s reason so the prep screen says where the instruction comes from.
    var note: String {
        switch self {
        case .source:
            return ""
        case .adapted:
            return " (Home-scale adaptation of the cited method.)"
        case .practice:
            return " (General good practice, not from the cited sources.)"
        }
    }
}

extension RecipeStep {
    /// A prep-screen step built from a researched step.
    init(recordStep step: RecipeRecordStep) {
        self.init(
            shortTitle: step.shortTitle,
            title: step.title,
            duration: step.duration,
            effect: step.action.effect,
            wait: step.waitLabel.map { RecipeWait(remaining: $0, progress: 0) },
            dos: step.dos,
            donts: step.donts,
            why: step.why + step.basis.note
        )
    }
}
