import Foundation

// MARK: - Recipes from the library

extension FertiliserRecipe {
    /// Every researched recipe, in Explore order. The data lives in `RecipeLibrary`, apart from the UI.
    static let all: [FertiliserRecipe] = RecipeLibrary.records.map { FertiliserRecipe(record: $0) }

    /// The recipe with this id, if the library has one.
    static func named(_ id: FertiliserRecipe.ID) -> FertiliserRecipe? {
        all.first { $0.id == id }
    }

    /// Convenience aliases used by previews and sample batches.
    static var kitchenCompost: FertiliserRecipe { named("compost") ?? all[0] }
    static var wormBinCompost: FertiliserRecipe { named("vermi") ?? all[0] }
    static var bananaPeelTea: FertiliserRecipe { named("banana") ?? all[0] }
    static var eggshellPowder: FertiliserRecipe { named("eggshell") ?? all[0] }

    /// Maps a researched record onto the fields the existing cards, recipe and prep screens draw.
    init(record: RecipeRecord) {
        self.init(
            id: record.id,
            category: record.category,
            typeLabel: record.typeLabel,
            name: record.name,
            art: record.appArt,
            readyIn: record.readyIn,
            effort: record.difficulty,
            gives: record.gives,
            tint: record.tint,
            spot: record.category == .fertiliser ? .bucket : .bin,
            notes: record.beforeYouStart,
            needs: record.ingredients.map(\.name) + record.equipment,
            steps: record.steps.map(RecipeStep.init(recordStep:)),
            readyNote: "\(record.storage) \(record.shelfLife)",
            usage: record.usage.map { RecipeUsage(symbol: $0.symbol, text: $0.text) },
            teaser: record.teaser,
            details: record.detailLines,
            amounts: record.ingredients.map(\.amountLine),
            safety: record.safety + record.warningSigns,
            evidence: "\(record.evidence.title). \(record.evidenceNote)",
            sources: record.sourceLines
        )
    }
}

// MARK: - Display lines

extension RecipeRecord {
    /// "Is it right for you?" lines: what it is, what it suits and what it doesn’t.
    var detailLines: [String] {
        var lines = [summary, "What it is: \(role)", "Makes: \(output)", "Where: \(environment)"]
        lines.append("Prep time: \(prepTime)")
        if !suitableFor.isEmpty {
            lines.append("Good for: \(suitableFor.joined(separator: "; "))")
        }
        if !notSuitableFor.isEmpty {
            lines.append("Not for: \(notSuitableFor.joined(separator: "; "))")
        }
        return lines
    }

    /// Each cited source with what it backs, for the recipe screen.
    var sourceLines: [RecipeSourceLine] {
        references.compactMap { reference in
            guard let source = RecipeLibrary.source(reference.sourceID) else {
                return nil
            }
            return RecipeSourceLine(
                title: source.title,
                organisation: source.organisation,
                url: URL(string: source.url),
                supports: reference.supports
            )
        }
    }
}

extension RecipeIngredient {
    /// "Cow dung: 500 g (or compost)".
    var amountLine: String {
        guard let alternative else {
            return "\(name): \(quantity)"
        }
        return "\(name): \(quantity) (or \(alternative.lowercased()))"
    }
}
