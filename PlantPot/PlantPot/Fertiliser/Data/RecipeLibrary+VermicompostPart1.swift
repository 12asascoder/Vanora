import Foundation

// MARK: - Vermicompost, part 1

private let vermiRecord = RecipeRecord(
    id: "vermi",
    category: .vermicompost,
    recipeType: "vermicompost",
    typeLabel: "Vermicompost",
    name: "Basic worm bin",
    teaser: "Red wigglers, scraps, bedding",
    gives: "Vermicompost (castings)",
    summary: "A ventilated bin with moist bedding and composting worms fed with chopped scraps.",
    difficulty: "Intermediate",
    prepTime: "1 hour",
    readyIn: "3–6 months",
    output: "Several kilograms of castings per bin",
    environment: "Indoors, balcony or shaded yard at 13–25 °C",
    evidence: .established,
    evidenceNote: "Bin size, bedding, moisture, feeding and timing from Oregon State and Clemson extension.",
    purpose: "Turns kitchen scraps into worm castings at home.",
    benefits: [
        "Castings are a fine, rich soil amendment",
        "Works in a small space"
    ],
    suitableFor: [
        "Pots, beds and seedlings (as part of potting mix)"
    ],
    notSuitableFor: [
        "Using pure castings as potting mix: mix them in"
    ],
    role: "Soil amendment with modest nutrients; not a complete fertiliser.",
    ingredients: [
        RecipeIngredient(
            name: "Red wigglers (Eisenia fetida)",
            quantity: "About 1 kg (2–2.5 lb) for a 50 litre bin",
            alternative: "Eudrilus eugeniae or Perionyx excavatus in warm regions"
        ),
        RecipeIngredient(
            name: "Shredded newspaper",
            quantity: "Enough for 10–15 cm of bedding",
            alternative: "Cardboard or soaked coir"
        ),
        RecipeIngredient(name: "Garden soil", quantity: "A handful (grit)", alternative: nil),
        RecipeIngredient(
            name: "Chopped fruit and vegetable scraps",
            quantity: "Up to 0.5 kg per kg of worms per week to start",
            alternative: nil
        )
    ],
    equipment: [
        "Bin of about 50 litres with lid",
        "Tray underneath",
        "Spray bottle"
    ],
    beforeYouStart: [
        "Worms need shade and 13–25 °C.",
        "No meat, dairy, oily, salty or spicy food, citrus, onion or garlic.",
        "Start feeding slowly; overfeeding is the most common problem."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Bin",
            title: "Prepare the bin",
            duration: "30 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Drill air holes in the lid and sides",
                "Keep the depth under 30 cm"
            ],
            donts: [
                "Don’t use a sealed box"
            ],
            why: "Worms feed near the surface and need air."
        ),
        RecipeRecordStep(
            shortTitle: "Bedding",
            title: "Add moist bedding",
            duration: "20 min",
            action: .mix,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Fill 10–15 cm of shredded paper or coir",
                "Moisten until damp like a wrung-out sponge",
                "Add a handful of soil"
            ],
            donts: [
                "Don’t use glossy paper"
            ],
            why: "Oregon State keeps bedding 75–85% moist; soil gives grit."
        ),
        RecipeRecordStep(
            shortTitle: "Worms",
            title: "Add the worms",
            duration: "5 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Spread the worms on top and let them burrow",
                "Keep the lid on"
            ],
            donts: [
                "Don’t use garden earthworms"
            ],
            why: "Composting worms live in the top layers; garden earthworms don’t."
        ),
        RecipeRecordStep(
            shortTitle: "Feed",
            title: "Feed chopped scraps weekly",
            duration: "3–6 months",
            action: .rest,
            basis: .source,
            waitLabel: "Feeding · 3–6 months",
            dos: [
                "Bury chopped scraps (1–2 cm) under the bedding",
                "Rotate where you bury them"
            ],
            donts: [
                "Don’t overfeed",
                "Don’t add citrus, onion, meat or dairy"
            ],
            why: "Small, buried portions prevent smells and flies."
        ),
        RecipeRecordStep(
            shortTitle: "Harvest",
            title: "Harvest the castings",
            duration: "1 hour",
            action: .strain,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Move contents to one side and add fresh bedding and food to the other",
                "Collect castings once worms move over"
            ],
            donts: [
                "Don’t throw away the worms"
            ],
            why: "Ready when most of the bin is dark, crumbly castings and little original bedding or food remains."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "leaf", text: "Mix castings as 1/4 to 1/3 of potting mix (Clemson)"),
        RecipeUsageLine(symbol: "square.stack.3d.up", text: "Or spread 2–5 cm around plants (Clemson)")
    ],
    storage: "Covered, slightly moist, in shade.",
    shelfLife: "Up to about a year if kept moist and cool (TNAU).",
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
            sourceID: "osuWorms",
            supports: """
                Red wigglers; bin size and depth; bedding 75–85% moist; feeding; temperature 55–77°F; 3–6 months; \
                harvesting methods; troubleshooting
                """
        ),
        RecipeReference(
            sourceID: "clemsonWorms",
            supports: "Bedding and soil; ready in 3–6 months; castings 1/4–1/3 of potting mix or 1–2 inches"
        ),
        RecipeReference(
            sourceID: "tnauVermicompost",
            supports: "Worm species; storage up to a year"
        )
    ],
    art: .worms,
    artLabel: "Worm bin"
)

private let bucketBinRecord = RecipeRecord(
    id: "bucketBin",
    category: .vermicompost,
    recipeType: "vermicompost",
    typeLabel: "Vermicompost",
    name: "Bucket worm bin",
    teaser: "Bucket, worms, newspaper",
    gives: "Small-scale castings",
    summary: "A 50 litre (14 gallon) container sized for a small household’s weekly scraps.",
    difficulty: "Easy",
    prepTime: "45 min",
    readyIn: "3–6 months",
    output: "A few kilograms of castings",
    environment: "Kitchen corner, balcony or utility area in shade",
    evidence: .established,
    evidenceNote: "Container size, worm amount and feeding rate from Oregon State EM 9034.",
    purpose: "A compact worm bin for 1–2 people.",
    benefits: [
        "Handles about 1 kg of scraps a week"
    ],
    suitableFor: [
        "Pots and seedlings"
    ],
    notSuitableFor: [
        "Large families (use a larger bin)"
    ],
    role: "Soil amendment.",
    ingredients: [
        RecipeIngredient(name: "Red wigglers", quantity: "1–1.2 kg (2–2.5 lb)", alternative: nil),
        RecipeIngredient(name: "Shredded newspaper", quantity: "10–15 cm of bedding", alternative: nil),
        RecipeIngredient(name: "Kitchen scraps", quantity: "About 1 kg (2 lb) per week", alternative: nil)
    ],
    equipment: [
        "50 litre (14 gal) bin with lid",
        "Drill",
        "Tray"
    ],
    beforeYouStart: [
        "Oregon State sizes 1 cubic foot of bin per pound of weekly food waste.",
        "No meat, dairy, oily, salty or spicy food, citrus, onion or garlic."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Drill",
            title: "Drill holes",
            duration: "20 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Drill small holes in the lid and upper sides",
                "Add a few drainage holes"
            ],
            donts: [
                "Don’t make holes big enough for worms to escape"
            ],
            why: "Airflow and drainage keep the bin healthy."
        ),
        RecipeRecordStep(
            shortTitle: "Bed",
            title: "Add bedding",
            duration: "15 min",
            action: .mix,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Add 10–15 cm moist shredded paper"
            ],
            donts: [
                "Don’t make it soggy"
            ],
            why: "Moist bedding is where the worms live."
        ),
        RecipeRecordStep(
            shortTitle: "Add",
            title: "Add worms and food",
            duration: "10 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Add 1–1.2 kg of worms",
                "Bury about 1 kg of chopped food per week"
            ],
            donts: [
                "Don’t add more food until the last lot is mostly eaten"
            ],
            why: "Oregon State pairs this bin size with 2 lb of food per week."
        ),
        RecipeRecordStep(
            shortTitle: "Wait",
            title: "Keep feeding and wait",
            duration: "3–6 months",
            action: .rest,
            basis: .source,
            waitLabel: "Feeding · 3–6 months",
            dos: [
                "Add bedding as it is eaten"
            ],
            donts: [
                "Don’t let it dry out"
            ],
            why: "Castings build up over months."
        ),
        RecipeRecordStep(
            shortTitle: "Harvest",
            title: "Harvest by dumping and sorting",
            duration: "1 hour",
            action: .strain,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Tip onto a sheet in light and make cones",
                "Scrape off castings as worms move down"
            ],
            donts: [
                "Don’t leave worms in sun for long"
            ],
            why: "Worms avoid light, so they move away from the surface of each cone."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "leaf", text: "1/4 to 1/3 of potting mix (Clemson)")
    ],
    storage: "Covered and slightly moist.",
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
            sourceID: "osuWorms",
            supports: """
                14 gallon bin with 2–2.5 lb worms and about 2 lb food per week; 1 cubic foot per lb of food waste; \
                dump-and-sort harvest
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
    artLabel: "Bucket bin"
)

extension RecipeLibrary {
    /// Vermicompost, part 1, in Explore order.
    static let vermicompostPart1: [RecipeRecord] = [
        vermiRecord,
        bucketBinRecord
    ]
}
