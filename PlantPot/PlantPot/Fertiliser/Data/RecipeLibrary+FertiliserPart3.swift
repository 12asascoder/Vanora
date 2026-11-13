import Foundation

// MARK: - Fertilisers, part 3

private let teaLeavesRecord = RecipeRecord(
    id: "teaLeaves",
    category: .fertiliser,
    recipeType: "compostInput",
    typeLabel: "Compost input",
    name: "Spent tea leaves for compost",
    teaser: "Used chai leaves, strainer, bin",
    gives: "Nitrogen-rich ‘green’",
    summary: "Rinsed, spent tea leaves are a nitrogen-rich green for compost and worm bins.",
    difficulty: "Easy",
    prepTime: "2 min a day",
    readyIn: "With your compost",
    output: "Feeds your compost or worm bin",
    environment: "Kitchen compost, pot composter or worm bin",
    evidence: .limited,
    evidenceNote: """
        Government and extension guides list used tea as a compost green (C:N about 20:1) and as worm food. No source \
        supports using tea leaves directly as a fertiliser.
        """,
    purpose: "Recycles kitchen tea waste as a compost ingredient.",
    benefits: [
        "A ‘green’ with a C:N ratio near 20:1 that helps compost heat and break down"
    ],
    suitableFor: [
        "Any plant, through finished compost or vermicompost"
    ],
    notSuitableFor: [
        "Direct sprinkling on pots: not supported; sugary milky chai residue attracts ants and mould"
    ],
    role: "A compost ingredient, not a fertiliser on its own.",
    ingredients: [
        RecipeIngredient(
            name: "Spent tea leaves",
            quantity: "As available (about a cup a day for a family)",
            alternative: nil
        ),
        RecipeIngredient(name: "Dry leaves or cocopeat", quantity: "Equal volume", alternative: nil)
    ],
    equipment: [
        "Strainer",
        "Compost bin or worm bin"
    ],
    beforeYouStart: [
        "Rinse leaves from milky chai: milk and sugar attract ants and smell.",
        "Plastic or nylon tea bags do not break down; open them and compost only the leaves.",
        "Remove staples from tea bags before adding them."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Rinse",
            title: "Rinse and drain",
            duration: "1 min",
            action: .strain,
            basis: .practice,
            waitLabel: nil,
            dos: [
                "Rinse milky chai leaves under water",
                "Drain well in a strainer"
            ],
            donts: [
                "Don’t add leaves swimming in milk or sugar"
            ],
            why: "Milk and sugar ferment and draw ants; plain leaves compost cleanly."
        ),
        RecipeRecordStep(
            shortTitle: "Bags",
            title: "Deal with tea bags",
            duration: "1 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Tear open plastic tea bags and use only the leaves",
                "Remove staples from paper bags"
            ],
            donts: [
                "Don’t add plastic tea bags whole"
            ],
            why: "SDSU lists plastic tea bags among things not to compost; Oregon State says remove staples."
        ),
        RecipeRecordStep(
            shortTitle: "Add",
            title: "Add with browns",
            duration: "1 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Mix with an equal volume of dry leaves or cocopeat",
                "Or bury in the worm bin with other scraps"
            ],
            donts: [
                "Don’t add a thick wet layer on its own"
            ],
            why: "Greens need browns to keep the compost airy and balanced."
        ),
        RecipeRecordStep(
            shortTitle: "Wait",
            title: "Use only finished compost",
            duration: "1–3 months",
            action: .rest,
            basis: .source,
            waitLabel: "Composting · 1–3 months",
            dos: [
                "Use the compost once it is dark, crumbly and earthy"
            ],
            donts: [
                "Don’t put fresh leaves on pots"
            ],
            why: "Unfinished material can harm roots."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "leaf", text: "Use the finished compost or vermicompost, not the leaves, on plants")
    ],
    storage: "Add daily, or keep drained leaves in a covered container for a few days.",
    shelfLife: "Not applicable.",
    safety: [
        "Never add leaves with milk and sugar unrinsed.",
        "Keep plastic tea-bag mesh out of compost."
    ],
    warningSigns: [
        "Ants or sour smell: residue was not rinsed. Add browns and turn."
    ],
    references: [
        RecipeReference(
            sourceID: "mohuaGuide",
            supports: "Used coffee and tea are greens with C:N about 20:1 (p. 7)"
        ),
        RecipeReference(
            sourceID: "osuWorms",
            supports: "Coffee grounds, filters and tea bags (staples removed) are acceptable worm food"
        ),
        RecipeReference(
            sourceID: "sdsuBasics",
            supports: "Do not compost plastic tea bags"
        )
    ],
    art: .pile,
    artLabel: "Tea"
)

private let riceRecord = RecipeRecord(
    id: "rice",
    category: .fertiliser,
    recipeType: "liquidFeed",
    typeLabel: "Liquid feed",
    name: "Fermented rice water",
    teaser: "Rice rinse water, jar, 3 days",
    gives: "Mild nutrients, microbes",
    summary: "Rice washing water left to ferment for 3 days, used as a mild watering supplement.",
    difficulty: "Easy",
    prepTime: "10 min",
    readyIn: "3 days",
    output: "About 600 ml from 1 cup of rice",
    environment: "Indoors or shaded balcony, at room temperature",
    evidence: .limited,
    evidenceNote: """
        A 2021 laboratory study found 3 days of fermentation raised beneficial bacteria and some nutrients in rice \
        wash water. It did not test plants or give a dose; the feeding rate here is a cautious home adaptation.
        """,
    purpose: "A mild supplement that reuses kitchen water. It will not replace compost or fertiliser.",
    benefits: [
        "Small amounts of nitrogen, phosphorus, potassium and other nutrients that rose after fermentation",
        "More beneficial bacteria after 3 days of fermentation (laboratory result)"
    ],
    suitableFor: [
        "Potted vegetables, herbs and ornamentals, on the soil"
    ],
    notSuitableFor: [
        "Seedlings in trays (starchy liquid can encourage mould)",
        "Spraying on leaves"
    ],
    role: "Supplementary feed with limited evidence. Not a complete fertiliser.",
    ingredients: [
        RecipeIngredient(name: "Uncooked rice", quantity: "1 cup (about 200 g)", alternative: nil),
        RecipeIngredient(
            name: "Clean water",
            quantity: "3 cups (about 600 ml), 3 parts water to 1 part rice",
            alternative: nil
        )
    ],
    equipment: [
        "Bowl",
        "Strainer",
        "Glass jar with loose lid or cloth",
        "Clean spoon"
    ],
    beforeYouStart: [
        "The research is a laboratory study only; it did not test effects on plants.",
        "Use the 3:1 water-to-rice ratio from the study and ferment for 3 days.",
        "A sour smell is normal; a rotten smell or slimy surface means discard it."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Wash",
            title: "Wash the rice in 3 cups of water",
            duration: "5 min",
            action: .mix,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Add 3 cups of water to 1 cup of rice",
                "Swirl and rub the grains for about 1 minute"
            ],
            donts: [
                "Don’t use water from cooking rice"
            ],
            why: "The study used washed (not cooked) rice water at 3 parts water to 1 part rice."
        ),
        RecipeRecordStep(
            shortTitle: "Strain",
            title: "Strain into a jar",
            duration: "2 min",
            action: .strain,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Pour the cloudy water into a clean jar",
                "Cook the rice as usual"
            ],
            donts: [
                "Don’t seal the jar airtight"
            ],
            why: "Gas forms as the water ferments, so it needs a loose cover."
        ),
        RecipeRecordStep(
            shortTitle: "Ferment",
            title: "Ferment for 3 days",
            duration: "3 days",
            action: .rest,
            basis: .source,
            waitLabel: "Fermenting · 3 days",
            dos: [
                "Keep at room temperature out of sun",
                "Stir once a day to let air in"
            ],
            donts: [
                "Don’t ferment longer than about a week"
            ],
            why: "In the study, day 3 gave the best balance of bacteria and nutrients; daily aeration was used."
        ),
        RecipeRecordStep(
            shortTitle: "Feed",
            title: "Water pots with it",
            duration: "5 min",
            action: .apply,
            basis: .adapted,
            waitLabel: nil,
            dos: [
                "Pour about 1 cup around the base of each pot on moist soil",
                "Use at most once a week (home adaptation)"
            ],
            donts: [
                "Don’t spray it on leaves",
                "Don’t replace regular watering with it"
            ],
            why: "No study gives a plant dose, so the app keeps it occasional and on the soil."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "drop", text: "About 1 cup per pot, poured on moist soil (home adaptation)"),
        RecipeUsageLine(symbol: "calendar", text: "At most once a week"),
        RecipeUsageLine(
            symbol: "exclamationmark.triangle",
            text: "Use within 1–2 days of finishing; discard if it smells rotten"
        )
    ],
    storage: "Covered jar at room temperature.",
    shelfLife: "Use within 1–2 days after the 3-day ferment (practical guidance; no source states a limit).",
    safety: [
        "Discard if it smells rotten or grows a slimy film.",
        "Do not use on leaves or seedling trays.",
        "Evidence is limited to a laboratory study."
    ],
    warningSigns: [
        "Fungus gnats or mould on the soil surface: stop using and let the soil dry between waterings."
    ],
    references: [
        RecipeReference(
            sourceID: "nabayiRice",
            supports: """
                3:1 water to rice; fermentation 0–9 days with daily aeration; 3 days gave the best results; laboratory \
                study without plant trials
                """
        )
    ],
    art: .rice,
    artLabel: "Rice water"
)

extension RecipeLibrary {
    /// Fertilisers, part 3, in Explore order.
    static let fertiliserPart3: [RecipeRecord] = [
        teaLeavesRecord,
        riceRecord
    ]
}
