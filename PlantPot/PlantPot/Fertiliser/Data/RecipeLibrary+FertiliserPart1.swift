import Foundation

// MARK: - Fertilisers, part 1

private let eggshellRecord = RecipeRecord(
    id: "eggshell",
    category: .fertiliser,
    recipeType: "soilAmendment",
    typeLabel: "Soil amendment",
    name: "Eggshell calcium powder",
    teaser: "Clean shells, tray, grinder",
    gives: "Slow calcium, mild liming",
    summary: "Dried, finely ground eggshells add slow-release calcium carbonate and gently raise soil pH.",
    difficulty: "Easy",
    prepTime: "20 min",
    readyIn: "1 day",
    output: "About 1 cup of powder from 2 to 3 dozen shells",
    environment: "Pots, balcony and terrace beds; best for acidic or neutral soil",
    evidence: .established,
    evidenceNote: """
        Calcium carbonate content and the pH effect are measured in a university field study. Benefit for a home pot \
        depends on soil pH and how fine the powder is.
        """,
    purpose: "A slow calcium and liming amendment, not a fertiliser that feeds plants quickly.",
    benefits: [
        "Calcium as calcium carbonate (eggshells are about 94–97% CaCO3)",
        "Raises soil pH slowly, like garden lime",
        "Grit for worm bins"
    ],
    suitableFor: [
        "Tomato, chilli and brinjal in slightly acidic soil",
        "Leafy vegetables in acidic potting mix"
    ],
    notSuitableFor: [
        "Acid-loving plants such as azalea, gardenia and blueberry",
        "Alkaline soils (pH above 7), common in many Indian regions"
    ],
    role: "Supplementary amendment. It supplies no nitrogen and almost no potassium or phosphorus.",
    ingredients: [
        RecipeIngredient(name: "Used eggshells", quantity: "24–36 shells (2–3 dozen)", alternative: nil)
    ],
    equipment: [
        "Bowl of water",
        "Baking tray",
        "Oven or sunny dry spot",
        "Mixer-grinder or mortar and pestle",
        "Airtight glass jar"
    ],
    beforeYouStart: [
        "Grind the shells to a fine powder: coarse pieces react with soil very slowly.",
        "Test or check your soil pH first. Eggshell acts like lime and is not useful in alkaline soil.",
        "Blossom-end rot in tomatoes is not always caused by low soil calcium; a soil test tells you."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Rinse",
            title: "Rinse the shells",
            duration: "5 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Rinse off egg white under running water",
                "Leave the inner membrane if it is hard to remove"
            ],
            donts: [
                "Don’t store unwashed shells, they smell and attract ants"
            ],
            why: "Clean shells dry faster and do not rot or attract pests."
        ),
        RecipeRecordStep(
            shortTitle: "Dry",
            title: "Dry them completely",
            duration: "1 day",
            action: .rest,
            basis: .source,
            waitLabel: "Drying · about 1 day",
            dos: [
                "Air-dry on a shelf or in sun for a day",
                "Or bake about 15 minutes at a low oven setting (about 95 °C)"
            ],
            donts: [
                "Don’t grind damp shells, the powder clumps"
            ],
            why: "Fully dry shells grind into a fine, free-flowing powder."
        ),
        RecipeRecordStep(
            shortTitle: "Grind",
            title: "Grind to a fine powder",
            duration: "5 min",
            action: .mix,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Grind in short bursts until it looks like flour",
                "Sieve and regrind any coarse bits"
            ],
            donts: [
                "Don’t leave flakes or large chips"
            ],
            why: "Finer particles react with soil much faster: in the Iowa study, coarse shell raised pH slowly."
        ),
        RecipeRecordStep(
            shortTitle: "Store",
            title: "Store in a dry jar",
            duration: "2 min",
            action: .strain,
            basis: .practice,
            waitLabel: nil,
            dos: [
                "Keep the lid tight and the jar dry"
            ],
            donts: [
                "Don’t let water get in"
            ],
            why: "Dry powder keeps indefinitely; moisture makes it cake."
        ),
        RecipeRecordStep(
            shortTitle: "Apply",
            title: "Mix into soil at planting",
            duration: "5 min",
            action: .apply,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Mix a handful into the planting hole of a tomato or chilli",
                "Or mix it into compost or a worm bin"
            ],
            donts: [
                "Don’t sprinkle it on top and expect quick results",
                "Don’t keep adding it every week"
            ],
            why: "Calcium only becomes available as the powder dissolves, which is faster in slightly acidic soil."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "leaf", text: "Tomato, chilli, brinjal: a handful mixed into the planting hole"),
        RecipeUsageLine(
            symbol: "arrow.triangle.2.circlepath",
            text: "Or add a few spoonfuls to compost or a worm bin as grit"
        ),
        RecipeUsageLine(
            symbol: "calendar",
            text: "Once per planting; repeat only if a soil test shows low calcium or low pH"
        )
    ],
    storage: "Airtight jar, dry place.",
    shelfLife: "Keeps indefinitely when dry (no source states a limit).",
    safety: [
        "Do not use on alkaline soil or around acid-loving plants: it raises pH.",
        "Wash shells well; raw egg residue can carry Salmonella and attracts ants.",
        "Calcium from shells is not available to plants straight away (UGA)."
    ],
    warningSigns: [
        "Bad smell from the jar: shells were not clean or dry. Discard and redo."
    ],
    references: [
        RecipeReference(
            sourceID: "ugaEggshells",
            supports: """
                Rinse, air-dry or bake about 15 min at low temperature, grind to powder; a handful in the tomato \
                planting hole; slow availability; soil test first
                """
        ),
        RecipeReference(
            sourceID: "isuEggshells",
            supports: """
                Eggshells are 94–97% calcium carbonate; coarse particles react slowly; eggshell raised soil pH like \
                aglime over time
                """
        ),
        RecipeReference(
            sourceID: "osuWorms",
            supports: "Ground eggshells as grit in a worm bin"
        )
    ],
    art: .eggshell,
    artLabel: "Eggshell"
)

private let coffeeAmendmentRecord = RecipeRecord(
    id: "coffeeAmendment",
    category: .fertiliser,
    recipeType: "soilAmendment",
    typeLabel: "Soil amendment",
    name: "Coffee grounds soil conditioner",
    teaser: "Used coffee grounds, trowel",
    gives: "Better soil structure",
    summary: "Used coffee grounds worked thinly into soil improve structure and add a little nitrogen over time.",
    difficulty: "Easy",
    prepTime: "10 min",
    readyIn: "Same day",
    output: "Treats about one 30 cm pot per 2 cups of grounds",
    environment: "Garden beds and large pots; not for seed trays",
    evidence: .established,
    evidenceNote: "Rates and cautions come from an Oregon State University Extension soil scientist.",
    purpose: "Improves soil structure and drainage. Grounds are not a major nutrient source.",
    benefits: [
        "Organic matter that improves structure and drainage",
        "About 1–2% nitrogen, released slowly as grounds break down"
    ],
    suitableFor: [
        "Established vegetables and ornamentals in beds or large pots"
    ],
    notSuitableFor: [
        "Seed trays and seedlings: caffeine residues can slow germination and growth",
        "Acid-loving plants expecting acidification: brewed grounds are near neutral (pH 6.5–6.8)"
    ],
    role: "Supplementary soil conditioner, not a complete fertiliser.",
    ingredients: [
        RecipeIngredient(name: "Used coffee grounds", quantity: "About 2 cups per 30 cm pot", alternative: nil),
        RecipeIngredient(
            name: "Nitrogen-rich material",
            quantity: "1 handful",
            alternative: "Finished compost or vermicompost"
        )
    ],
    equipment: [
        "Sealed container for grounds",
        "Hand trowel"
    ],
    beforeYouStart: [
        "Use a thin layer only: overuse can tie up nitrogen and harm plants.",
        "Grounds alone are not plant food; pair them with compost."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Collect",
            title: "Collect and cool the grounds",
            duration: "A few days",
            action: .gather,
            basis: .source,
            waitLabel: "Collecting · a few days",
            dos: [
                "Store used grounds in a sealed container",
                "Paper filters can go in too"
            ],
            donts: [
                "Don’t leave wet grounds open, they mould and smell"
            ],
            why: "A sealed container keeps grounds usable until you have enough."
        ),
        RecipeRecordStep(
            shortTitle: "Spread",
            title: "Spread a thin layer",
            duration: "5 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Spread about 1 cm (half an inch) over the soil surface"
            ],
            donts: [
                "Don’t pile grounds thicker than this"
            ],
            why: "Oregon State recommends half an inch worked into 4 inches of soil; more can harm plants."
        ),
        RecipeRecordStep(
            shortTitle: "Mix",
            title: "Work it into the top 10 cm",
            duration: "5 min",
            action: .mix,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Mix into the top 10 cm (4 inches) of soil",
                "Add a handful of compost at the same time"
            ],
            donts: [
                "Don’t leave a bare crust of grounds on top"
            ],
            why: "Mixing stops a water-repelling crust and the compost offsets nitrogen tie-up."
        ),
        RecipeRecordStep(
            shortTitle: "Water",
            title: "Water and mulch",
            duration: "2 min",
            action: .apply,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Water in",
                "Cover with dry leaves or other mulch if left near the surface"
            ],
            donts: [
                "Don’t repeat more than a few times a year in the same pot (home adaptation)"
            ],
            why: "Mulch keeps the surface from drying out and repelling water."
        )
    ],
    usage: [
        RecipeUsageLine(
            symbol: "square.stack.3d.up",
            text: "1 cm layer mixed into the top 10 cm of soil (scaled from 1/2 inch into 4 inches)"
        ),
        RecipeUsageLine(symbol: "leaf", text: "For established plants in beds and large pots"),
        RecipeUsageLine(symbol: "calendar", text: "A few times a year at most (home adaptation)")
    ],
    storage: "Sealed container until used.",
    shelfLife: "Use within a few weeks of collecting (practical guidance).",
    safety: [
        "Never use on seedlings or seed trays.",
        "Too much can tie up nitrogen and slow growth.",
        "Do not rely on grounds to acidify soil for acid-loving plants."
    ],
    warningSigns: [
        "Yellowing after applying: nitrogen tie-up. Add compost and stop adding grounds."
    ],
    references: [
        RecipeReference(
            sourceID: "osuCoffee",
            supports: """
                1–2% nitrogen; pH 6.5–6.8; half inch worked into 4 inches; add nitrogen source; cover with mulch; seed \
                germination and growth cautions; store sealed
                """
        )
    ],
    art: .pile,
    artLabel: "Coffee"
)

extension RecipeLibrary {
    /// Fertilisers, part 1, in Explore order.
    static let fertiliserPart1: [RecipeRecord] = [
        eggshellRecord,
        coffeeAmendmentRecord
    ]
}
