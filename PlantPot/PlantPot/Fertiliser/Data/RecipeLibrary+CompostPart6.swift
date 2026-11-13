import Foundation

// MARK: - Compost, part 6

private let sheetCompostRecord = RecipeRecord(
    id: "sheetCompost",
    category: .compost,
    recipeType: "inPlace",
    typeLabel: "Garden compost",
    name: "Cardboard and leaf sheet compost",
    teaser: "Cardboard, dry leaves, greens",
    gives: "New bed, weed control",
    summary: "Layers of cardboard, browns and greens built on a bed and left to rot in place for 6 months.",
    difficulty: "Easy",
    prepTime: "2 hours",
    readyIn: "At least 6 months",
    output: "A new planting bed",
    environment: "Garden ground or raised bed",
    evidence: .established,
    evidenceNote: "Layering and timing from Oregon State University Extension.",
    purpose: "Builds a new bed and smothers weeds while composting in place.",
    benefits: [
        "Builds soil and suppresses weeds"
    ],
    suitableFor: [
        "New vegetable or flower beds"
    ],
    notSuitableFor: [
        "Small pots"
    ],
    role: "Soil builder.",
    ingredients: [
        RecipeIngredient(name: "Plain brown cardboard", quantity: "To cover the area", alternative: nil),
        RecipeIngredient(name: "Dry leaves", quantity: "Layers 2–3 cm", alternative: nil),
        RecipeIngredient(name: "Green scraps or grass", quantity: "Layers 2–3 cm", alternative: nil)
    ],
    equipment: [
        "Spade",
        "Water can"
    ],
    beforeYouStart: [
        "Remove tape and glossy print from cardboard.",
        "It takes at least 6 months."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Base",
            title: "Lay wet cardboard",
            duration: "30 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Overlap cardboard over the area",
                "Wet it thoroughly"
            ],
            donts: [
                "Don’t use glossy or taped cardboard"
            ],
            why: "Cardboard smothers weeds and becomes compost."
        ),
        RecipeRecordStep(
            shortTitle: "Layer",
            title: "Layer browns and greens",
            duration: "1 hour",
            action: .mix,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Alternate 2–3 cm layers to 45–90 cm high"
            ],
            donts: [
                "Don’t add meat or dairy"
            ],
            why: "Oregon State builds 18 inches to 3 feet of thin layers."
        ),
        RecipeRecordStep(
            shortTitle: "Wait",
            title: "Leave at least 6 months",
            duration: "6+ months",
            action: .rest,
            basis: .source,
            waitLabel: "Composting · 6+ months",
            dos: [
                "Water in dry weather"
            ],
            donts: [
                "Don’t plant immediately"
            ],
            why: "Oregon State says at least 6 months."
        ),
        RecipeRecordStep(
            shortTitle: "Plant",
            title: "Plant into the bed",
            duration: "30 min",
            action: .apply,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Plant once layers have broken down"
            ],
            donts: [
                "Don’t dig deeply"
            ],
            why: "The bed is ready when layers become crumbly."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "leaf", text: "Plant directly into the finished bed")
    ],
    storage: "Not applicable.",
    shelfLife: "Not applicable.",
    safety: [
        "No meat or dairy.",
        "Remove plastic tape."
    ],
    warningSigns: [
        "Dry layers: water them."
    ],
    references: [
        RecipeReference(
            sourceID: "osuSystems",
            supports: "Sheet mulching: 1-inch layers over cardboard, 18 inches to 3 feet high, at least 6 months"
        )
    ],
    art: .leaves,
    artLabel: "Sheet compost"
)

private let pitCompostRecord = RecipeRecord(
    id: "pitCompost",
    category: .compost,
    recipeType: "pitCompost",
    typeLabel: "Garden compost",
    name: "Home compost pit",
    teaser: "Pit, layered waste, cow dung",
    gives: "Farm-style compost",
    summary: "A small, shaded version of FAO’s Indore-style Coimbatore pit with layered waste and dung.",
    difficulty: "Advanced",
    prepTime: "Half a day",
    readyIn: "About 4 months",
    output: "Large batch",
    environment: "Garden or farm with space for a pit",
    evidence: .adapted,
    evidenceNote: """
        Layering, moisture and timing from FAO’s Coimbatore method. The pit is scaled down for homes; MoHUA’s \
        accelerator can replace dung slurry.
        """,
    purpose: "Composts mixed garden and kitchen waste in a pit.",
    benefits: [
        "Large volume of compost",
        "Uses farm or garden waste"
    ],
    suitableFor: [
        "Beds once finished"
    ],
    notSuitableFor: [
        "Balconies"
    ],
    role: "Soil conditioner.",
    ingredients: [
        RecipeIngredient(name: "Mixed plant waste", quantity: "Layers 15–20 cm thick", alternative: nil),
        RecipeIngredient(
            name: "Cow dung slurry",
            quantity: "5 cm layer between waste layers",
            alternative: "Compost accelerator"
        ),
        RecipeIngredient(name: "Water", quantity: "To 50–60% moisture", alternative: nil),
        RecipeIngredient(name: "Mud", quantity: "To plaster the top", alternative: nil)
    ],
    equipment: [
        "Spade",
        "Shaded site",
        "Bucket"
    ],
    beforeYouStart: [
        "FAO’s pit is 360 × 180 × 90 cm; a smaller pit (for example 1 × 1 × 0.9 m) is an adaptation.",
        "Pick a shaded, well-drained spot."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Dig",
            title: "Dig a shaded pit",
            duration: "2 hours",
            action: .gather,
            basis: .adapted,
            waitLabel: nil,
            dos: [
                "Dig about 1 × 1 m and 90 cm deep in shade"
            ],
            donts: [
                "Don’t dig where water collects"
            ],
            why: "FAO uses 90 cm depth; the smaller area suits homes."
        ),
        RecipeRecordStep(
            shortTitle: "Layer",
            title: "Layer waste and dung",
            duration: "1 hour",
            action: .mix,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Add 15–20 cm of waste, then 5 cm of wet dung slurry",
                "Moisten to 50–60%"
            ],
            donts: [
                "Don’t pack it down hard"
            ],
            why: "FAO’s Coimbatore method alternates waste and dung."
        ),
        RecipeRecordStep(
            shortTitle: "Seal",
            title: "Plaster the top with mud",
            duration: "30 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Fill above ground level and plaster with mud"
            ],
            donts: [
                "Don’t leave gaps"
            ],
            why: "The mud cover keeps moisture and heat in."
        ),
        RecipeRecordStep(
            shortTitle: "Turn",
            title: "Turn after 4 weeks",
            duration: "4 weeks",
            action: .rest,
            basis: .source,
            waitLabel: "First phase · 4 weeks",
            dos: [
                "After 4 weeks, turn the pile and re-plaster"
            ],
            donts: [
                "Don’t let it dry"
            ],
            why: "FAO turns the pit once at 4 weeks."
        ),
        RecipeRecordStep(
            shortTitle: "Mature",
            title: "Leave to mature",
            duration: "About 3 months",
            action: .rest,
            basis: .source,
            waitLabel: "Maturing · about 3 months",
            dos: [
                "Leave covered"
            ],
            donts: [
                "Don’t harvest early"
            ],
            why: "FAO gives about 4 months in total."
        ),
        RecipeRecordStep(
            shortTitle: "Harvest",
            title: "Harvest and sieve",
            duration: "1 hour",
            action: .strain,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Dig out and sieve"
            ],
            donts: [
                "Don’t use unfinished compost"
            ],
            why: "Ready when dark brown, crumbly and earthy-smelling, with the original scraps no longer visible."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "leaf", text: "Spread 2–5 cm on beds (home adaptation)")
    ],
    storage: "Covered heap.",
    shelfLife: "Several months (practical guidance).",
    safety: [
        "Wear gloves.",
        "Do not use unfinished compost."
    ],
    warningSigns: [
        "Smell: too wet; add dry waste."
    ],
    references: [
        RecipeReference(
            sourceID: "faoComposting",
            supports: """
                Coimbatore method: pit 360 × 180 × 90 cm in shade; 15–20 cm waste and 5 cm wet dung layers; 50–60% \
                moisture; mud plaster; turn at 4 weeks; ready in about 4 months
                """
        ),
        RecipeReference(
            sourceID: "mohuaGuide",
            supports: "Accelerator as an alternative starter (pp. 6–8)"
        )
    ],
    art: .pile,
    artLabel: "Pit"
)

extension RecipeLibrary {
    /// Compost, part 6, in Explore order.
    static let compostPart6: [RecipeRecord] = [
        sheetCompostRecord,
        pitCompostRecord
    ]
}
