import Foundation

// MARK: - Vermicompost, part 3

private let dungTubRecord = RecipeRecord(
    id: "dungTub",
    category: .vermicompost,
    recipeType: "vermicompost",
    typeLabel: "Vermicompost",
    name: "Cow-dung vermicompost tub",
    teaser: "Tub, sand, soil, dung, worms",
    gives: "Farm-style vermicompost",
    summary: "TNAU’s layered bed of husk, sand and soil with pre-digested waste and dung, scaled to a tub.",
    difficulty: "Advanced",
    prepTime: "3 weeks pre-digestion",
    readyIn: "75–100 days",
    output: "Large batch",
    environment: "Shaded yard or terrace",
    evidence: .adapted,
    evidenceNote: """
        Bedding layers, pre-digestion, moisture and harvest from TNAU; amounts scaled to a 1 × 1 × 0.5 m tub, which is \
        TNAU’s own stocking unit.
        """,
    purpose: "Vermicompost from garden waste and cow dung.",
    benefits: [
        "TNAU reports about 0.5–1.5% N, 0.1–0.3% P and 0.15–0.56% K in vermicompost"
    ],
    suitableFor: [
        "All plants"
    ],
    notSuitableFor: [
        "Pure castings as potting mix"
    ],
    role: "Organic manure with modest nutrients.",
    ingredients: [
        RecipeIngredient(name: "Rice husk, sawdust or coir", quantity: "3 cm layer", alternative: nil),
        RecipeIngredient(name: "Sand", quantity: "3 cm layer", alternative: nil),
        RecipeIngredient(name: "Garden soil", quantity: "3 cm layer", alternative: nil),
        RecipeIngredient(
            name: "Plant waste with dried cow dung",
            quantity: "Waste mixed with about 30% dung",
            alternative: nil
        ),
        RecipeIngredient(
            name: "Composting worms",
            quantity: "1 kg (about 1,000) per 1 × 1 × 0.5 m bed",
            alternative: nil
        )
    ],
    equipment: [
        "Tub or tank about 1 × 1 × 0.5 m",
        "Shade cover",
        "Sieve (3 mm)",
        "Gloves"
    ],
    beforeYouStart: [
        "Use dried cattle dung; TNAU advises against pig, poultry and goat dung.",
        "Pre-digest the waste for about 20 days first."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Predigest",
            title: "Pre-digest waste with dung",
            duration: "About 20 days",
            action: .rest,
            basis: .source,
            waitLabel: "Pre-digesting · about 20 days",
            dos: [
                "Mix waste with about 30% dung and sprinkle with dung slurry",
                "Keep moist and shaded"
            ],
            donts: [
                "Don’t add worms to fresh, heating waste"
            ],
            why: "TNAU pre-digests waste for 20 days so it doesn’t heat and kill worms."
        ),
        RecipeRecordStep(
            shortTitle: "Layers",
            title: "Lay the bedding layers",
            duration: "30 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Lay 3 cm husk or coir, then 3 cm sand, then 3 cm soil"
            ],
            donts: [
                "Don’t skip the drainage layers"
            ],
            why: "Layers drain excess water."
        ),
        RecipeRecordStep(
            shortTitle: "Load",
            title: "Add waste and worms",
            duration: "30 min",
            action: .mix,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Add the pre-digested waste",
                "Release 1 kg of worms"
            ],
            donts: [
                "Don’t overfill"
            ],
            why: "TNAU stocks about 1 kg of worms per 1 × 1 × 0.5 m bed."
        ),
        RecipeRecordStep(
            shortTitle: "Moisten",
            title: "Keep moist in shade",
            duration: "75–100 days",
            action: .rest,
            basis: .source,
            waitLabel: "Composting · 75–100 days",
            dos: [
                "Keep about 40–60% moisture",
                "Cover with sacking"
            ],
            donts: [
                "Don’t let it dry out or flood"
            ],
            why: "TNAU pages give 40% and 60%; aim for damp, not wet."
        ),
        RecipeRecordStep(
            shortTitle: "Harvest",
            title: "Stop watering and harvest",
            duration: "1 hour",
            action: .strain,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Stop watering a few days before harvest",
                "Sieve through 3 mm and dry in shade"
            ],
            donts: [
                "Don’t sun-dry for long"
            ],
            why: "Ready when most of the bin is dark, crumbly castings and little original bedding or food remains."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "leaf", text: "1/4 to 1/3 of potting mix (Clemson)"),
        RecipeUsageLine(symbol: "square.stack.3d.up", text: "Spread 2–5 cm on beds")
    ],
    storage: "Dark, cool place with at least 40% moisture.",
    shelfLife: "Up to 1 year (TNAU).",
    safety: [
        "Keep the bin out of direct sun and rain; worms die above about 30 °C.",
        "No meat, dairy, oily, salty or spicy food, citrus, onion or garlic.",
        "Wash hands after handling castings.",
        "Wear gloves with dung."
    ],
    warningSigns: [
        "Bad smell: overfeeding or too wet. Stop feeding, add dry bedding.",
        "Fruit flies: bury food and cover with bedding.",
        "Worms crawling out: too wet, too hot or too acidic."
    ],
    references: [
        RecipeReference(
            sourceID: "tnauVermicompost",
            supports: """
                Species; 1 kg worms per 1×1×0.5 m; bedding layers; 30% dung; 20-day pre-digestion; moisture; storage \
                up to 1 year; nutrient ranges
                """
        ),
        RecipeReference(
            sourceID: "tnauRecycling",
            supports: "Dung:waste ratios; 40% moisture; 75–100 days; stop watering before harvest; 3 mm sieve"
        ),
        RecipeReference(
            sourceID: "clemsonWorms",
            supports: "Castings 1/4–1/3 of potting mix"
        )
    ],
    art: .worms,
    artLabel: "Dung tub"
)

private let vermicastRecord = RecipeRecord(
    id: "vermicast",
    category: .vermicompost,
    recipeType: "processing",
    typeLabel: "Vermicompost",
    name: "Vermicast harvest and screening",
    teaser: "Sheet, lamp, 3 mm sieve",
    gives: "Clean, sieved castings",
    summary: "How to separate worms from castings, screen them through 3 mm and store them.",
    difficulty: "Easy",
    prepTime: "1 hour",
    readyIn: "Same day",
    output: "Sieved castings from one bin",
    environment: "Shaded area with good light",
    evidence: .established,
    evidenceNote: "Harvest methods from Oregon State; sieve size and storage from TNAU.",
    purpose: "Turns a finished worm bin into clean, usable castings.",
    benefits: [
        "Fine, even castings for potting mix"
    ],
    suitableFor: [
        "Potting mixes and top-dressing"
    ],
    notSuitableFor: [
        "Unfinished bins with lots of food"
    ],
    role: "Processing step.",
    ingredients: [
        RecipeIngredient(name: "Finished worm bin", quantity: "1 bin", alternative: nil)
    ],
    equipment: [
        "Plastic sheet",
        "Lamp or bright daylight",
        "Sieve with 3 mm holes",
        "Bag or bucket"
    ],
    beforeYouStart: [
        "Stop adding food about a week before harvesting."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Stop",
            title: "Stop feeding a week before",
            duration: "1 week",
            action: .rest,
            basis: .practice,
            waitLabel: "Waiting · 1 week",
            dos: [
                "Stop adding food"
            ],
            donts: [
                "Don’t harvest mid-feed"
            ],
            why: "Less food left makes sorting cleaner."
        ),
        RecipeRecordStep(
            shortTitle: "Cones",
            title: "Make cones in the light",
            duration: "20 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Tip onto a sheet and form small cones",
                "Wait about 20 minutes"
            ],
            donts: [
                "Don’t leave worms in hot sun"
            ],
            why: "Worms move away from light to the bottom of each cone."
        ),
        RecipeRecordStep(
            shortTitle: "Scrape",
            title: "Scrape off castings",
            duration: "20 min",
            action: .mix,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Scrape the top layer of each cone",
                "Repeat until worms are left"
            ],
            donts: [
                "Don’t lose the worms"
            ],
            why: "Oregon State’s dump-and-sort method."
        ),
        RecipeRecordStep(
            shortTitle: "Sieve",
            title: "Sieve through 3 mm",
            duration: "15 min",
            action: .strain,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Sieve castings through 3 mm mesh",
                "Return lumps and worms to the bin"
            ],
            donts: [
                "Don’t sieve when soaking wet"
            ],
            why: "TNAU sieves through 3 mm."
        ),
        RecipeRecordStep(
            shortTitle: "Store",
            title: "Store damp and dark",
            duration: "5 min",
            action: .apply,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Bag and keep cool, dark and slightly moist"
            ],
            donts: [
                "Don’t let it dry completely"
            ],
            why: "TNAU stores at 40% moisture for up to a year."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "leaf", text: "1/4 to 1/3 of potting mix (Clemson)")
    ],
    storage: "Dark, cool, at least 40% moisture.",
    shelfLife: "Up to 1 year (TNAU).",
    safety: [
        "Wash hands after handling castings."
    ],
    warningSigns: [
        "Sour smell: too wet; spread to air-dry."
    ],
    references: [
        RecipeReference(
            sourceID: "osuWorms",
            supports: "Dump-and-sort with cones and about 20 minutes; bait-and-switch; scoop methods"
        ),
        RecipeReference(
            sourceID: "tnauRecycling",
            supports: "Sieve 3 mm"
        ),
        RecipeReference(
            sourceID: "tnauVermicompost",
            supports: "Storage dark, cool, 40% moisture, up to 1 year"
        ),
        RecipeReference(
            sourceID: "clemsonWorms",
            supports: "Castings 1/4–1/3 of potting mix"
        )
    ],
    art: .worms,
    artLabel: "Castings"
)

extension RecipeLibrary {
    /// Vermicompost, part 3, in Explore order.
    static let vermicompostPart3: [RecipeRecord] = [
        dungTubRecord,
        vermicastRecord
    ]
}
