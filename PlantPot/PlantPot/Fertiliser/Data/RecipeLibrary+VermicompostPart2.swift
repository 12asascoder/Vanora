import Foundation

// MARK: - Vermicompost, part 2

private let twoSidedBinRecord = RecipeRecord(
    id: "twoSidedBin",
    category: .vermicompost,
    recipeType: "vermicompost",
    typeLabel: "Vermicompost",
    name: "Two-sided household worm bin",
    teaser: "Divided box, coir, worms",
    gives: "Continuous castings",
    summary: "MoHUA’s divided 60 × 60 cm box: fill one side, then switch so worms migrate and castings mature.",
    difficulty: "Intermediate",
    prepTime: "1–2 hours",
    readyIn: "About 2 months per side",
    output: "Steady supply for a family",
    environment: "Shaded balcony, utility area or yard at 18–25 °C",
    evidence: .established,
    evidenceNote: "Container, bedding, waiting period, feeding rate and switching from the MoHUA guidebook.",
    purpose: "Lets you harvest one side while worms keep working on the other.",
    benefits: [
        "Continuous harvest",
        "Worms move by themselves, no sorting"
    ],
    suitableFor: [
        "All pots and beds"
    ],
    notSuitableFor: [
        "Pure castings as potting mix"
    ],
    role: "Soil amendment.",
    ingredients: [
        RecipeIngredient(name: "Composting worms", quantity: "1 kg", alternative: nil),
        RecipeIngredient(
            name: "Bedding mix",
            quantity: "Soaked coir plus dry leaves soaked in dung water",
            alternative: nil
        ),
        RecipeIngredient(name: "Cardboard and crushed eggshells", quantity: "A layer in the bedding", alternative: nil),
        RecipeIngredient(name: "Kitchen scraps", quantity: "600–750 g a day once established", alternative: nil)
    ],
    equipment: [
        "Divided box, 60 × 60 × 30–45 cm",
        "Lid",
        "Spray bottle"
    ],
    beforeYouStart: [
        "Wait 7–10 days after making the bedding before adding worms.",
        "No meat, dairy, oily, salty or spicy food, citrus, onion or garlic."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Bed",
            title: "Prepare the bedding",
            duration: "1 hour",
            action: .mix,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Layer soaked coir, leaves soaked in dung water, cardboard and crushed eggshells"
            ],
            donts: [
                "Don’t add worms yet"
            ],
            why: "MoHUA prepares bedding first so it is ready for worms."
        ),
        RecipeRecordStep(
            shortTitle: "Rest",
            title: "Let the bedding settle",
            duration: "7–10 days",
            action: .rest,
            basis: .source,
            waitLabel: "Settling · 7–10 days",
            dos: [
                "Keep it moist and covered"
            ],
            donts: [
                "Don’t add food"
            ],
            why: "Waiting lets any heat from the bedding pass."
        ),
        RecipeRecordStep(
            shortTitle: "Worms",
            title: "Add worms to one side",
            duration: "10 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Add 1 kg of worms to side one"
            ],
            donts: [
                "Don’t overfeed in the first week"
            ],
            why: "The guide uses 1 kg of worms per box."
        ),
        RecipeRecordStep(
            shortTitle: "Feed",
            title: "Feed side one",
            duration: "2–3 weeks",
            action: .rest,
            basis: .source,
            waitLabel: "Filling side one · 2–3 weeks",
            dos: [
                "Feed up to 600–750 g a day",
                "Water every 2–3 days to keep moist"
            ],
            donts: [
                "Don’t add citrus, onion, garlic, oily or spicy food"
            ],
            why: "1 kg of worms eats about 600–750 g a day."
        ),
        RecipeRecordStep(
            shortTitle: "Switch",
            title: "Switch to side two",
            duration: "10 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Lift the divider gap or open it; start feeding side two only"
            ],
            donts: [
                "Don’t feed side one now"
            ],
            why: "Worms move to the fresh food, leaving castings behind."
        ),
        RecipeRecordStep(
            shortTitle: "Harvest",
            title: "Harvest side one",
            duration: "30 min",
            action: .strain,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Collect the castings once worms have moved"
            ],
            donts: [
                "Don’t take worms with the castings"
            ],
            why: "Ready when most of the bin is dark, crumbly castings and little original bedding or food remains."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "leaf", text: "1/4 to 1/3 of potting mix (Clemson)")
    ],
    storage: "Shade, slightly moist.",
    shelfLife: "Up to about a year (TNAU).",
    safety: [
        "Keep the bin out of direct sun and rain; worms die above about 30 °C.",
        "No meat, dairy, oily, salty or spicy food, citrus, onion or garlic.",
        "Wash hands after handling castings."
    ],
    warningSigns: [
        "Bad smell: overfeeding or too wet. Stop feeding, add dry bedding.",
        "Fruit flies: bury food and cover with bedding.",
        "Worms crawling out: too wet, too hot or too acidic."
    ],
    references: [
        RecipeReference(
            sourceID: "mohuaGuide",
            supports: """
                Household vermicomposting: 60 × 60 cm box 30–45 cm deep with divider; bedding of coir, dung-soaked \
                leaves, cardboard and eggshells; wait 7–10 days; 1 kg worms eat 600–750 g/day; 18–25 °C; water every \
                2–3 days; switch sides after 2–3 weeks (pp. 30–33)
                """
        ),
        RecipeReference(
            sourceID: "clemsonWorms",
            supports: "Castings 1/4–1/3 of potting mix"
        ),
        RecipeReference(
            sourceID: "tnauVermicompost",
            supports: "Storage up to a year"
        )
    ],
    art: .worms,
    artLabel: "Two-sided bin"
)

private let leafVermiRecord = RecipeRecord(
    id: "leafVermi",
    category: .vermicompost,
    recipeType: "vermicompost",
    typeLabel: "Vermicompost",
    name: "Dry leaf and veg-scrap vermicompost",
    teaser: "Dry leaves, dung water, scraps",
    gives: "Castings from garden waste",
    summary: "Dry leaves pre-soaked in dung water as bedding and food, topped up with vegetable scraps.",
    difficulty: "Intermediate",
    prepTime: "2 weeks pre-soak",
    readyIn: "3–6 months",
    output: "Castings plus used leaves",
    environment: "Shaded balcony or yard",
    evidence: .established,
    evidenceNote: "Leaf pre-treatment from MoHUA; feeding rules from Oregon State.",
    purpose: "Uses fallen leaves as worm food and bedding.",
    benefits: [
        "Recycles dry leaves",
        "Castings for pots"
    ],
    suitableFor: [
        "All pots and beds"
    ],
    notSuitableFor: [
        "Eucalyptus and walnut leaves"
    ],
    role: "Soil amendment.",
    ingredients: [
        RecipeIngredient(name: "Dry leaves", quantity: "Enough for 15 cm of bedding", alternative: nil),
        RecipeIngredient(
            name: "Cow dung",
            quantity: "1 kg mixed in a bucket of water",
            alternative: "Finished compost"
        ),
        RecipeIngredient(name: "Worms", quantity: "1 kg", alternative: nil),
        RecipeIngredient(name: "Vegetable scraps", quantity: "Chopped, a few times a week", alternative: nil)
    ],
    equipment: [
        "Worm bin",
        "Bucket",
        "Gloves"
    ],
    beforeYouStart: [
        "Soak leaves in dung water for 2 weeks to soften them.",
        "Avoid eucalyptus and walnut leaves."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Soak",
            title: "Soak leaves in dung water",
            duration: "2 weeks",
            action: .rest,
            basis: .source,
            waitLabel: "Soaking · 2 weeks",
            dos: [
                "Soak dry leaves in dung water",
                "Keep in shade"
            ],
            donts: [
                "Don’t use dung that smells of chemicals"
            ],
            why: "MoHUA pre-soaks leaves so worms can eat them."
        ),
        RecipeRecordStep(
            shortTitle: "Bed",
            title: "Make the bed",
            duration: "20 min",
            action: .mix,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Drain and spread 15 cm of soaked leaves in the bin"
            ],
            donts: [
                "Don’t make it soggy"
            ],
            why: "Damp, not wet, bedding keeps worms healthy."
        ),
        RecipeRecordStep(
            shortTitle: "Worms",
            title: "Add worms",
            duration: "5 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Add worms on top"
            ],
            donts: [
                "Don’t add food for the first few days"
            ],
            why: "Worms settle into the bedding."
        ),
        RecipeRecordStep(
            shortTitle: "Feed",
            title: "Feed chopped scraps",
            duration: "3–6 months",
            action: .rest,
            basis: .source,
            waitLabel: "Feeding · 3–6 months",
            dos: [
                "Bury scraps under leaves a few times a week"
            ],
            donts: [
                "Don’t add citrus, onion, meat or dairy"
            ],
            why: "Buried food avoids flies."
        ),
        RecipeRecordStep(
            shortTitle: "Harvest",
            title: "Harvest castings",
            duration: "1 hour",
            action: .strain,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Collect castings once leaves have broken down"
            ],
            donts: [
                "Don’t remove worms"
            ],
            why: "Ready when most of the bin is dark, crumbly castings and little original bedding or food remains."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "leaf", text: "1/4 to 1/3 of potting mix (Clemson)")
    ],
    storage: "Shade, slightly moist.",
    shelfLife: "Up to about a year (TNAU).",
    safety: [
        "Keep the bin out of direct sun and rain; worms die above about 30 °C.",
        "No meat, dairy, oily, salty or spicy food, citrus, onion or garlic.",
        "Wash hands after handling castings.",
        "Avoid eucalyptus and walnut leaves."
    ],
    warningSigns: [
        "Bad smell: overfeeding or too wet. Stop feeding, add dry bedding.",
        "Fruit flies: bury food and cover with bedding.",
        "Worms crawling out: too wet, too hot or too acidic."
    ],
    references: [
        RecipeReference(
            sourceID: "mohuaGuide",
            supports: "Dry leaves soaked in dung water for 2 weeks as bedding; leaves to avoid (pp. 30–43)"
        ),
        RecipeReference(
            sourceID: "osuWorms",
            supports: "Feeding, foods to avoid, 3–6 months"
        ),
        RecipeReference(
            sourceID: "clemsonWorms",
            supports: "Castings 1/4–1/3 of potting mix"
        ),
        RecipeReference(
            sourceID: "tnauVermicompost",
            supports: "Storage up to a year"
        )
    ],
    art: .worms,
    artLabel: "Leaf worms"
)

extension RecipeLibrary {
    /// Vermicompost, part 2, in Explore order.
    static let vermicompostPart2: [RecipeRecord] = [
        twoSidedBinRecord,
        leafVermiRecord
    ]
}
