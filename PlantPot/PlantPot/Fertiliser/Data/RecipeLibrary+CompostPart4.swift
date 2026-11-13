import Foundation

// MARK: - Compost, part 4

private let coffeeCompostRecord = RecipeRecord(
    id: "coffeeCompost",
    category: .compost,
    recipeType: "aerobicCompost",
    typeLabel: "Garden compost",
    name: "Coffee and leaf compost",
    teaser: "Leaves, grass, coffee grounds",
    gives: "Balanced compost",
    summary: "Oregon State’s 3 leaves : 1 grass : 1 coffee grounds mix, with grounds kept under 20%.",
    difficulty: "Easy",
    prepTime: "1 hour",
    readyIn: "3–6 months",
    output: "A garden pile or bin",
    environment: "Garden or yard bin",
    evidence: .established,
    evidenceNote: "Ratio, limit and timing from Oregon State University Extension.",
    purpose: "Uses café or kitchen coffee grounds in a balanced compost.",
    benefits: [
        "Organic matter",
        "Grounds add nitrogen as a compost green"
    ],
    suitableFor: [
        "All plants once finished"
    ],
    notSuitableFor: [
        "Seedlings in unfinished compost"
    ],
    role: "Soil conditioner.",
    ingredients: [
        RecipeIngredient(name: "Dry leaves", quantity: "3 parts by volume", alternative: nil),
        RecipeIngredient(name: "Fresh grass clippings", quantity: "1 part", alternative: nil),
        RecipeIngredient(
            name: "Used coffee grounds",
            quantity: "1 part (no more than 20% of the pile)",
            alternative: nil
        )
    ],
    equipment: [
        "Compost bin",
        "Fork",
        "Bucket to measure"
    ],
    beforeYouStart: [
        "Keep grounds to 20% or less of the pile.",
        "Paper filters can go in too."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Measure",
            title: "Measure 3 : 1 : 1",
            duration: "15 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Measure 3 buckets leaves, 1 grass, 1 coffee grounds"
            ],
            donts: [
                "Don’t exceed 20% grounds"
            ],
            why: "Oregon State’s tested mix for compost with grounds."
        ),
        RecipeRecordStep(
            shortTitle: "Mix",
            title: "Mix and moisten",
            duration: "30 min",
            action: .mix,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Mix well and moisten like a wrung-out sponge"
            ],
            donts: [
                "Don’t make it soggy"
            ],
            why: "Even mixing avoids clumps of grounds."
        ),
        RecipeRecordStep(
            shortTitle: "Turn",
            title: "Turn every few weeks",
            duration: "3–6 months",
            action: .rest,
            basis: .practice,
            waitLabel: "Composting · 3–6 months",
            dos: [
                "Turn and water as needed"
            ],
            donts: [
                "Don’t let it dry out"
            ],
            why: "Turning speeds breakdown."
        ),
        RecipeRecordStep(
            shortTitle: "Harvest",
            title: "Harvest when finished",
            duration: "30 min",
            action: .strain,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Sieve and use"
            ],
            donts: [
                "Don’t use unfinished compost"
            ],
            why: "Ready when dark brown, crumbly and earthy-smelling, with the original scraps no longer visible."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "leaf", text: "Mix 1 part with 2–3 parts soil (home adaptation)")
    ],
    storage: "Covered.",
    shelfLife: "Several months (practical guidance).",
    safety: [
        "Keep grounds at 20% or less.",
        "Do not use unfinished compost."
    ],
    warningSigns: [
        "Smell: add leaves and turn."
    ],
    references: [
        RecipeReference(
            sourceID: "osuCoffee",
            supports: "Compost mix 3 leaves : 1 grass : 1 grounds, grounds no more than 20%, ready in 3–6 months"
        )
    ],
    art: .pile,
    artLabel: "Coffee compost"
)

private let leafRecord = RecipeRecord(
    id: "leaf",
    category: .compost,
    recipeType: "leafMould",
    typeLabel: "Leaf compost",
    name: "Leaf mould in bags",
    teaser: "Dry leaves, pierced bag, water",
    gives: "Soil conditioner, mulch",
    summary: "Moist fallen leaves left in pierced bags break down slowly into crumbly leaf mould.",
    difficulty: "Easy",
    prepTime: "20 min",
    readyIn: "1–2 years",
    output: "About one bag of leaf mould per bag of leaves, much reduced in volume",
    environment: "Any shaded corner, balcony or yard",
    evidence: .established,
    evidenceNote: "Method and timing are from the Royal Horticultural Society; leaves to avoid from MoHUA.",
    purpose: "A soil conditioner and mulch made from fallen leaves.",
    benefits: [
        "Improves soil structure and water holding",
        "Good mulch and, when well rotted, seed-sowing mix"
    ],
    suitableFor: [
        "Mulch for all plants",
        "Potting and seed mixes when over 2 years old"
    ],
    notSuitableFor: [
        "Not a feed: leaf mould is low in nutrients"
    ],
    role: "Soil conditioner, low in nutrients; not a fertiliser.",
    ingredients: [
        RecipeIngredient(name: "Fallen leaves", quantity: "1 large bag", alternative: nil),
        RecipeIngredient(name: "Water", quantity: "Enough to moisten", alternative: nil)
    ],
    equipment: [
        "Black bin bag or sack",
        "Fork or pencil to pierce holes",
        "Tie"
    ],
    beforeYouStart: [
        "Avoid eucalyptus and walnut leaves, which MoHUA lists as unsuitable.",
        "Leaves must be moist; dry leaves barely rot.",
        "Shredding or mowing leaves first speeds it up."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Collect",
            title: "Collect fallen leaves",
            duration: "15 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Rake up fallen leaves",
                "Shred them if you can"
            ],
            donts: [
                "Don’t include eucalyptus or walnut leaves"
            ],
            why: "Smaller pieces break down faster."
        ),
        RecipeRecordStep(
            shortTitle: "Wet",
            title: "Moisten the leaves",
            duration: "5 min",
            action: .mix,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Wet dry leaves until damp throughout"
            ],
            donts: [
                "Don’t soak them in a puddle"
            ],
            why: "RHS says to moisten leaves so fungi can break them down."
        ),
        RecipeRecordStep(
            shortTitle: "Bag",
            title: "Bag and pierce",
            duration: "5 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Fill the bag, tie it",
                "Pierce holes all over"
            ],
            donts: [
                "Don’t seal it airtight"
            ],
            why: "Holes let air in; the bag keeps moisture."
        ),
        RecipeRecordStep(
            shortTitle: "Wait",
            title: "Leave for 1 to 2 years",
            duration: "1–2 years",
            action: .rest,
            basis: .source,
            waitLabel: "Rotting · 1–2 years",
            dos: [
                "Store in shade",
                "Check moisture now and then"
            ],
            donts: [
                "Don’t let it dry out"
            ],
            why: "RHS says leaf mould takes up to 2 years."
        ),
        RecipeRecordStep(
            shortTitle: "Use",
            title: "Use as mulch or mix",
            duration: "15 min",
            action: .apply,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Use under-2-year mould as a 5 cm mulch",
                "Use older, finer mould in seed and potting mixes"
            ],
            donts: [
                "Don’t treat it as fertiliser"
            ],
            why: "RHS gives these uses by age."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "square.stack.3d.up", text: "Mulch at least 5 cm deep (RHS)"),
        RecipeUsageLine(symbol: "leaf", text: "Mould over 2 years old: use in seed and potting mixes (RHS)")
    ],
    storage: "Keep in the bags until used.",
    shelfLife: "Keeps for years once made (practical guidance).",
    safety: [
        "Avoid eucalyptus and walnut leaves.",
        "Wear gloves; old leaves can harbour moulds."
    ],
    warningSigns: [
        "Leaves dry and unchanged after months: add water."
    ],
    references: [
        RecipeReference(
            sourceID: "rhsLeafmould",
            supports: """
                Bin bags pierced or a wire cage; moisten leaves; about 2 years; mulch at least 5 cm; seed compost from \
                older leaf mould
                """
        ),
        RecipeReference(
            sourceID: "mohuaGuide",
            supports: "Avoid eucalyptus and walnut leaves (pp. 38–43)"
        )
    ],
    art: .leaves,
    artLabel: "Leaf mould"
)

extension RecipeLibrary {
    /// Compost, part 4, in Explore order.
    static let compostPart4: [RecipeRecord] = [
        coffeeCompostRecord,
        leafRecord
    ]
}
