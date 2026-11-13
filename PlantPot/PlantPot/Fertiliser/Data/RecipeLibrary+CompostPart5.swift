import Foundation

// MARK: - Compost, part 5

private let leafMeshRecord = RecipeRecord(
    id: "leafMesh",
    category: .compost,
    recipeType: "leafMould",
    typeLabel: "Leaf compost",
    name: "Mesh leaf composter",
    teaser: "Wire mesh ring, dry leaves, water",
    gives: "Leaf compost",
    summary: "A 120 × 90 cm mesh ring filled with moistened dry leaves, ready in about 3 months.",
    difficulty: "Easy",
    prepTime: "1 hour",
    readyIn: "About 90 days",
    output: "A large batch for societies and big gardens",
    environment: "Yard, society compound or campus",
    evidence: .established,
    evidenceNote: "Size and timing are from the MoHUA guidebook.",
    purpose: "Composts large volumes of fallen leaves instead of burning them.",
    benefits: [
        "Organic matter and mulch"
    ],
    suitableFor: [
        "Beds and mulching"
    ],
    notSuitableFor: [
        "Not a feed"
    ],
    role: "Soil conditioner.",
    ingredients: [
        RecipeIngredient(name: "Dry leaves", quantity: "Enough to fill the ring", alternative: nil),
        RecipeIngredient(name: "Water", quantity: "To moisten", alternative: nil),
        RecipeIngredient(name: "Compost or accelerator", quantity: "Optional, a few handfuls", alternative: nil)
    ],
    equipment: [
        "Wire mesh, 4 m × 90 cm",
        "Wire ties",
        "Rake",
        "Water can"
    ],
    beforeYouStart: [
        "Avoid eucalyptus and walnut leaves.",
        "Never burn leaves; compost them."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Ring",
            title: "Make the mesh ring",
            duration: "30 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Form mesh into a ring 120 cm across and 90 cm high",
                "Tie the ends"
            ],
            donts: [
                "Don’t place on concrete without drainage"
            ],
            why: "These are the guidebook dimensions."
        ),
        RecipeRecordStep(
            shortTitle: "Fill",
            title: "Fill and moisten in layers",
            duration: "30 min",
            action: .mix,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Add leaves in layers",
                "Water each layer"
            ],
            donts: [
                "Don’t add eucalyptus or walnut leaves"
            ],
            why: "Moisture lets microbes and fungi work."
        ),
        RecipeRecordStep(
            shortTitle: "Turn",
            title: "Turn and water monthly",
            duration: "About 90 days",
            action: .rest,
            basis: .practice,
            waitLabel: "Composting · about 90 days",
            dos: [
                "Mix and water when dry"
            ],
            donts: [
                "Don’t let it dry out"
            ],
            why: "Turning keeps it aerated."
        ),
        RecipeRecordStep(
            shortTitle: "Harvest",
            title: "Harvest",
            duration: "30 min",
            action: .strain,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Lift the ring and fork out the compost"
            ],
            donts: [
                "Don’t use unfinished leaves in pots"
            ],
            why: "Ready when dark brown, crumbly and earthy-smelling, with the original scraps no longer visible."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "square.stack.3d.up", text: "Mulch beds 5 cm deep"),
        RecipeUsageLine(symbol: "leaf", text: "Mix into beds")
    ],
    storage: "Covered pile or bags.",
    shelfLife: "Keeps for months (practical guidance).",
    safety: [
        "Avoid eucalyptus and walnut leaves.",
        "Wear gloves."
    ],
    warningSigns: [
        "Dry and unchanged: water and turn."
    ],
    references: [
        RecipeReference(
            sourceID: "mohuaGuide",
            supports: """
                Leaf composting: mesh ring 120 cm diameter × 90 cm high, about 90 days; avoid eucalyptus and walnut \
                (pp. 38–43)
                """
        )
    ],
    art: .leaves,
    artLabel: "Leaf bin"
)

private let trenchRecord = RecipeRecord(
    id: "trench",
    category: .compost,
    recipeType: "inPlace",
    typeLabel: "Garden compost",
    name: "Trench composting",
    teaser: "Spade, kitchen scraps, garden bed",
    gives: "Feeds soil in place",
    summary: "Bury kitchen scraps in a 30–40 cm trench under at least 20 cm of soil and plant later.",
    difficulty: "Easy",
    prepTime: "20 min",
    readyIn: "1 month to 1 year",
    output: "Enriched soil in the trench",
    environment: "Garden beds with soil",
    evidence: .established,
    evidenceNote: "Dimensions and timing from University of Nebraska–Lincoln and Oregon State extension.",
    purpose: "Composts scraps where plants will grow, with no bin.",
    benefits: [
        "Improves soil in place",
        "No turning"
    ],
    suitableFor: [
        "Vegetable beds between seasons"
    ],
    notSuitableFor: [
        "Balconies or pots"
    ],
    role: "Soil conditioner.",
    ingredients: [
        RecipeIngredient(name: "Raw fruit and vegetable scraps", quantity: "A few days’ worth", alternative: nil)
    ],
    equipment: [
        "Spade",
        "Marker sticks"
    ],
    beforeYouStart: [
        "No meat, bones or fat.",
        "Cover with at least 20 cm of soil so animals don’t dig it up."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Dig",
            title: "Dig a trench",
            duration: "15 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Dig 30–40 cm deep and 20–25 cm wide"
            ],
            donts: [
                "Don’t dig near existing plant roots"
            ],
            why: "UNL recommends 12–15 inches deep and 8–10 inches wide."
        ),
        RecipeRecordStep(
            shortTitle: "Fill",
            title: "Add scraps",
            duration: "5 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Chop scraps and spread in the trench",
                "Mix with a little soil"
            ],
            donts: [
                "Don’t add meat, bones or fat"
            ],
            why: "Mixing with soil speeds breakdown."
        ),
        RecipeRecordStep(
            shortTitle: "Cover",
            title: "Cover with 20 cm of soil",
            duration: "5 min",
            action: .mix,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Backfill at least 20 cm of soil",
                "Mark the spot"
            ],
            donts: [
                "Don’t leave scraps near the surface"
            ],
            why: "At least 8 inches of soil keeps pests away."
        ),
        RecipeRecordStep(
            shortTitle: "Wait",
            title: "Wait before planting",
            duration: "1 month–1 year",
            action: .rest,
            basis: .source,
            waitLabel: "Breaking down · 1–12 months",
            dos: [
                "Plant over it once scraps are no longer visible"
            ],
            donts: [
                "Don’t plant seeds directly on fresh scraps"
            ],
            why: "UNL gives 1 month to 1 year depending on conditions."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "leaf", text: "Plant over the trench once scraps have broken down"),
        RecipeUsageLine(symbol: "calendar", text: "Rotate trench locations over 3 years (UNL)")
    ],
    storage: "Not applicable.",
    shelfLife: "Not applicable.",
    safety: [
        "No meat, bones or fat.",
        "Keep at least 20 cm of soil over scraps."
    ],
    warningSigns: [
        "Animals digging: bury deeper."
    ],
    references: [
        RecipeReference(
            sourceID: "unlTrench",
            supports: """
                12–15 inches deep, 8–10 inches wide, at least 8 inches soil cover; no meat, bones or fat; 1 month to 1 \
                year; 3-year rotation
                """
        ),
        RecipeReference(
            sourceID: "osuSystems",
            supports: "In-place composting: bury at least 12 inches deep with at least 8 inches of soil"
        )
    ],
    art: .pile,
    artLabel: "Trench"
)

extension RecipeLibrary {
    /// Compost, part 5, in Explore order.
    static let compostPart5: [RecipeRecord] = [
        leafMeshRecord,
        trenchRecord
    ]
}
