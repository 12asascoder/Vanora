import Foundation

// MARK: - Fertilisers, part 6

private let potManureRecord = RecipeRecord(
    id: "potManure",
    category: .fertiliser,
    recipeType: "fermentedPreparation",
    typeLabel: "Fermented preparation",
    name: "Pot manure",
    teaser: "Dung, urine, jaggery, clay pot",
    gives: "Liquid soil feed",
    summary: "TNAU’s buried clay-pot ferment of dung, urine and jaggery at one-fifth scale, diluted 1 to 14.",
    difficulty: "Intermediate",
    prepTime: "30 min",
    readyIn: "7 days",
    output: "About 2 litres before diluting",
    environment: "Garden soil where a small pot can be buried; not for flats without soil",
    evidence: .adapted,
    evidenceNote: "Ingredients, burial, timing and dilution are from TNAU. Quantities are scaled to one-fifth.",
    purpose: "A fermented liquid feed for the soil of vegetables and flowers.",
    benefits: [
        "Liquid organic feed from farm inputs (TNAU on-farm kitchen practice)"
    ],
    suitableFor: [
        "Vegetables and flowers in beds or large pots, on the soil"
    ],
    notSuitableFor: [
        "Leaves",
        "Seedlings",
        "Edible plants close to harvest (precaution)"
    ],
    role: "Supplementary feed; TNAU gives no nutrient figures.",
    ingredients: [
        RecipeIngredient(name: "Fresh cow dung", quantity: "1 kg", alternative: nil),
        RecipeIngredient(name: "Cow urine", quantity: "1 litre", alternative: nil),
        RecipeIngredient(name: "Jaggery", quantity: "100 g", alternative: nil)
    ],
    equipment: [
        "Clay pot, about 3 litres",
        "Spade",
        "Gloves",
        "Strainer"
    ],
    beforeYouStart: [
        "TNAU buries the pot in a 3-foot pit; a small pot only needs burying up to its neck (adaptation).",
        "Make it outdoors; wear gloves.",
        "Always dilute 1 to 14 before use."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Mix",
            title: "Mix the ingredients",
            duration: "10 min",
            action: .mix,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Mix 1 kg dung, 1 litre urine and 100 g jaggery in the clay pot"
            ],
            donts: [
                "Don’t fill the pot to the brim"
            ],
            why: "These are TNAU’s pot manure ingredients at one-fifth scale."
        ),
        RecipeRecordStep(
            shortTitle: "Bury",
            title: "Cover and bury the pot",
            duration: "15 min",
            action: .gather,
            basis: .adapted,
            waitLabel: nil,
            dos: [
                "Cover the mouth with a lid or cloth",
                "Bury the pot in soil up to its neck in shade"
            ],
            donts: [
                "Don’t bury it in a waterlogged spot"
            ],
            why: "Burial keeps the temperature steady; a small pot needs a shallower hole than TNAU’s 3 ft pit."
        ),
        RecipeRecordStep(
            shortTitle: "Wait",
            title: "Leave for 7 days",
            duration: "7 days",
            action: .rest,
            basis: .source,
            waitLabel: "Fermenting · 7 days",
            dos: [
                "Leave it undisturbed"
            ],
            donts: [
                "Don’t open it daily"
            ],
            why: "TNAU’s pot manure is ready in 7 days."
        ),
        RecipeRecordStep(
            shortTitle: "Dilute",
            title: "Strain and dilute 1 to 14",
            duration: "10 min",
            action: .strain,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Strain the liquid",
                "Mix 1 cup with 14 cups of water"
            ],
            donts: [
                "Don’t use it undiluted"
            ],
            why: "TNAU dilutes liquid manures 1 litre in 14 litres of water."
        ),
        RecipeRecordStep(
            shortTitle: "Feed",
            title: "Pour on the soil",
            duration: "10 min",
            action: .apply,
            basis: .adapted,
            waitLabel: nil,
            dos: [
                "Pour about 500 ml of the diluted feed around each large pot"
            ],
            donts: [
                "Don’t spray on leaves"
            ],
            why: "The per-pot amount is a home adaptation; TNAU gives field application."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "drop", text: "Dilute 1 part to 14 parts water"),
        RecipeUsageLine(symbol: "leaf", text: "About 500 ml per large pot, on moist soil (home adaptation)"),
        RecipeUsageLine(symbol: "calendar", text: "Every 2–3 weeks (home adaptation)")
    ],
    storage: "Covered container in shade once strained.",
    shelfLife: "Not stated by TNAU; use within a week of straining (practical guidance).",
    safety: [
        "Wear gloves and wash hands.",
        "Always dilute 1:14.",
        "Precaution: do not pour on edible leaves near harvest."
    ],
    warningSigns: [
        "Maggots or overflow: the pot was too full or not covered."
    ],
    references: [
        RecipeReference(
            sourceID: "tnauFarmKitchen",
            supports: """
                Pot manure: 5 kg dung, 5 L urine, 0.5 kg jaggery in an earthen pot buried in a 3 ft pit, ready in 7 \
                days; liquid formulations at 1 L in 14 L water
                """
        )
    ],
    art: .wash,
    artLabel: "Pot manure"
)

extension RecipeLibrary {
    /// Fertilisers, part 6, in Explore order.
    static let fertiliserPart6: [RecipeRecord] = [
        potManureRecord
    ]
}
