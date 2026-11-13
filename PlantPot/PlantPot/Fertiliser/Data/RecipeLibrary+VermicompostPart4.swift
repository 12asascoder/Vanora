import Foundation

// MARK: - Vermicompost, part 4

private let vermiwashRecord = RecipeRecord(
    id: "vermiwash",
    category: .vermicompost,
    recipeType: "liquid",
    typeLabel: "Vermicompost liquid",
    name: "Vermiwash",
    teaser: "Vermicompost, jute bag, water",
    gives: "Liquid spray",
    summary: "TNAU’s jute-bag dip of fresh vermicompost in water, scaled to 1 kg in 1 litre and sprayed at 1:20.",
    difficulty: "Easy",
    prepTime: "15 min",
    readyIn: "Same day",
    output: "About 1 litre",
    environment: "Anywhere with a bucket",
    evidence: .adapted,
    evidenceNote: "Dip method and spray dilution from TNAU; amounts scaled to one-tenth.",
    purpose: "A liquid made from vermicompost, used as a dilute spray.",
    benefits: [
        "Soluble nutrients and microbes from vermicompost (TNAU)"
    ],
    suitableFor: [
        "Vegetables and flowers as a dilute spray or soil drench"
    ],
    notSuitableFor: [
        "Undiluted use"
    ],
    role: "Supplementary growth promoter.",
    ingredients: [
        RecipeIngredient(name: "Fresh vermicompost", quantity: "1 kg, from an active bed", alternative: nil),
        RecipeIngredient(name: "Water", quantity: "1 litre", alternative: nil)
    ],
    equipment: [
        "Jute or cloth bag",
        "Bucket",
        "Sprayer"
    ],
    beforeYouStart: [
        "Use a jute bag, not plastic.",
        "Always dilute 1 to 20 before spraying."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Bag",
            title: "Bag the vermicompost",
            duration: "5 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Put 1 kg of fresh vermicompost in a jute bag"
            ],
            donts: [
                "Don’t use a plastic bag"
            ],
            why: "TNAU uses a jute bag."
        ),
        RecipeRecordStep(
            shortTitle: "Dip",
            title: "Dip 5 times in water",
            duration: "5 min",
            action: .mix,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Dip the bag 5 times in 1 litre of water"
            ],
            donts: [
                "Don’t leave it soaking for days"
            ],
            why: "TNAU dips the bag five times."
        ),
        RecipeRecordStep(
            shortTitle: "Dilute",
            title: "Dilute 1 to 20",
            duration: "2 min",
            action: .strain,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Mix 50 ml vermiwash in 1 litre of water"
            ],
            donts: [
                "Don’t spray it neat"
            ],
            why: "TNAU dilutes 1 litre in 20 litres."
        ),
        RecipeRecordStep(
            shortTitle: "Spray",
            title: "Spray in the evening",
            duration: "10 min",
            action: .apply,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Spray leaves or drench soil, 3–4 times in the season"
            ],
            donts: [
                "Don’t spray in midday sun"
            ],
            why: "TNAU gives 3–4 applications."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "drop", text: "50 ml in 1 litre of water (1:20)"),
        RecipeUsageLine(symbol: "calendar", text: "3–4 times in a season (TNAU)")
    ],
    storage: "Covered bottle in shade.",
    shelfLife: "Use within a few days (practical; not stated by TNAU).",
    safety: [
        "Always dilute.",
        "Return the used vermicompost to your bin or beds."
    ],
    warningSigns: [
        "Foul smell: discard."
    ],
    references: [
        RecipeReference(
            sourceID: "tnauFarmKitchen",
            supports: """
                Vermiwash: 10 kg vermicompost in a jute bag dipped 5 times in 10 L water; spray 1 L in 20 L water; 3–4 \
                applications
                """
        )
    ],
    art: .wash,
    artLabel: "Vermiwash"
)

private let wormTeaRecord = RecipeRecord(
    id: "wormTea",
    category: .vermicompost,
    recipeType: "liquid",
    typeLabel: "Vermicompost liquid",
    name: "Worm-casting tea",
    teaser: "Castings, water, overnight",
    gives: "Gentle liquid feed",
    summary: "Castings steeped overnight in water, used on the soil of ornamental plants.",
    difficulty: "Easy",
    prepTime: "5 min",
    readyIn: "Overnight",
    output: "About 1 litre",
    environment: "Anywhere",
    evidence: .adapted,
    evidenceNote: """
        Clemson describes steeping castings overnight but gives no ratio; the ratio here is a home adaptation. UConn’s \
        food-safety advice on compost tea applies.
        """,
    purpose: "A quick liquid made from castings.",
    benefits: [
        "Carries soluble nutrients from castings"
    ],
    suitableFor: [
        "Ornamentals and houseplants, on the soil"
    ],
    notSuitableFor: [
        "Edible plants (UConn compost-tea precaution)"
    ],
    role: "Supplementary feed.",
    ingredients: [
        RecipeIngredient(name: "Finished worm castings", quantity: "1 cup", alternative: nil),
        RecipeIngredient(name: "Water", quantity: "1 litre", alternative: nil)
    ],
    equipment: [
        "Jar",
        "Cloth for straining"
    ],
    beforeYouStart: [
        "The ratio is a home adaptation.",
        "Do not add molasses or sugar."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Steep",
            title: "Steep castings overnight",
            duration: "Overnight",
            action: .rest,
            basis: .source,
            waitLabel: "Steeping · overnight",
            dos: [
                "Stir 1 cup castings into 1 litre water",
                "Leave overnight"
            ],
            donts: [
                "Don’t add molasses or sugar"
            ],
            why: "Clemson steeps castings overnight."
        ),
        RecipeRecordStep(
            shortTitle: "Strain",
            title: "Strain",
            duration: "5 min",
            action: .strain,
            basis: .practice,
            waitLabel: nil,
            dos: [
                "Strain through cloth"
            ],
            donts: [
                "Don’t store it"
            ],
            why: "Solids can go back in the bin."
        ),
        RecipeRecordStep(
            shortTitle: "Feed",
            title: "Pour on soil",
            duration: "5 min",
            action: .apply,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Pour on the soil of ornamentals"
            ],
            donts: [
                "Don’t use on edibles"
            ],
            why: "UConn advises compost teas for non-edible plants."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "drop", text: "Pour on the soil of ornamentals"),
        RecipeUsageLine(symbol: "calendar", text: "Every 2–3 weeks (home adaptation)")
    ],
    storage: "Do not store.",
    shelfLife: "Use the same day (practical guidance).",
    safety: [
        "Use on non-edible plants only.",
        "No sugar or molasses."
    ],
    warningSigns: [
        "Bad smell: discard."
    ],
    references: [
        RecipeReference(
            sourceID: "clemsonWorms",
            supports: "Worm tea: castings steeped overnight (no ratio given)"
        ),
        RecipeReference(
            sourceID: "uconnSafety",
            supports: "Compost tea pathogen risk; molasses; use on non-edibles"
        )
    ],
    art: .wash,
    artLabel: "Worm tea"
)

extension RecipeLibrary {
    /// Vermicompost, part 4, in Explore order.
    static let vermicompostPart4: [RecipeRecord] = [
        vermiwashRecord,
        wormTeaRecord
    ]
}
