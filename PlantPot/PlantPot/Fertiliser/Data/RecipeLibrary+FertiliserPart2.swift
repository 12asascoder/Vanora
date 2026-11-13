import Foundation

// MARK: - Fertilisers, part 2

private let woodAshRecord = RecipeRecord(
    id: "woodAsh",
    category: .fertiliser,
    recipeType: "soilAmendment",
    typeLabel: "Soil amendment",
    name: "Wood ash potash",
    teaser: "Cool hardwood ash, sieve, gloves",
    gives: "Potassium, raises pH",
    summary: "Sieved ash from clean, untreated wood supplies potassium and acts as a liming agent.",
    difficulty: "Easy",
    prepTime: "15 min",
    readyIn: "Same day",
    output: "A small jar treats several pots for a year",
    environment: "Garden beds and large pots with acidic soil only",
    evidence: .established,
    evidenceNote: """
        Composition, rates and cautions come from Oregon State and Oklahoma State extension. Pot doses are scaled from \
        the per-area rate.
        """,
    purpose: "A potassium source and liming material for acidic, low-potassium soil.",
    benefits: [
        "About 6% potassium as K2O on average (range 3.6–8.9%)",
        "Raises soil pH (about 20% as effective as lime)",
        "Some calcium and magnesium"
    ],
    suitableFor: [
        "Fruiting vegetables and flowering plants in acidic soil (pH below 7) that is low in potassium"
    ],
    notSuitableFor: [
        "Acid-loving plants: blueberry, azalea, rhododendron, ferns",
        "Soils with pH above 7, common in many Indian gardens",
        "Seedlings and seed beds"
    ],
    role: "Supplementary amendment for potassium and pH; it supplies no nitrogen.",
    ingredients: [
        RecipeIngredient(
            name: "Cool ash from untreated wood",
            quantity: "About 30 g per 30 cm pot per year",
            alternative: "Ash from dry twigs and prunings"
        )
    ],
    equipment: [
        "Metal bucket with lid",
        "Sieve with 6–12 mm holes",
        "Gloves, dust mask, eye protection"
    ],
    beforeYouStart: [
        "Only ash from untreated wood: never coal, charcoal briquettes, paper, cardboard or painted wood.",
        "Check soil pH first; ash raises pH and harms plants in alkaline soil.",
        "Ash is strongly alkaline (pH about 11.6). Handle it like a harsh cleaner."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Cool",
            title: "Let the ash go cold",
            duration: "1–2 days",
            action: .rest,
            basis: .practice,
            waitLabel: "Cooling · 1–2 days",
            dos: [
                "Keep ash in a closed metal bucket until completely cold"
            ],
            donts: [
                "Don’t put warm ash in plastic or near anything that burns"
            ],
            why: "Embers can stay hot for days."
        ),
        RecipeRecordStep(
            shortTitle: "Sieve",
            title: "Sieve out lumps",
            duration: "10 min",
            action: .strain,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Wear gloves and a mask",
                "Sieve through 6–12 mm mesh; window screen is too fine"
            ],
            donts: [
                "Don’t sieve on a windy day"
            ],
            why: "Large chunks don’t spread evenly and concentrate salts in one spot."
        ),
        RecipeRecordStep(
            shortTitle: "Measure",
            title: "Measure a small dose",
            duration: "2 min",
            action: .gather,
            basis: .adapted,
            waitLabel: nil,
            dos: [
                "Weigh about 30 g for a 30 cm pot for the whole year",
                "Split it into 2 or 3 smaller doses"
            ],
            donts: [
                "Don’t guess with handfuls"
            ],
            why: "30 g per pot is scaled from the maximum of 10 lb per 100 sq ft per year."
        ),
        RecipeRecordStep(
            shortTitle: "Apply",
            title: "Rake into moist soil",
            duration: "5 min",
            action: .apply,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Sprinkle evenly on moist soil",
                "Rake in lightly",
                "Apply about 2 weeks before planting"
            ],
            donts: [
                "Don’t pile ash around stems",
                "Don’t apply to seedlings or at sowing"
            ],
            why: "Salts in ash can burn tender roots; spreading thinly avoids that."
        )
    ],
    usage: [
        RecipeUsageLine(
            symbol: "scalemass",
            text: "No more than about 30 g per 30 cm pot per year (scaled from 10 lb/100 sq ft)"
        ),
        RecipeUsageLine(symbol: "drop", text: "Rake into moist soil about 2 weeks before planting"),
        RecipeUsageLine(symbol: "calendar", text: "Once a year at most; recheck pH before reapplying")
    ],
    storage: "Dry, covered metal container away from children.",
    shelfLife: "Keeps while dry; damp ash loses soluble potassium (practical guidance).",
    safety: [
        "Never use ash from coal, charcoal briquettes, rubbish, cardboard, painted or treated wood.",
        "Wear gloves, mask and eye protection; ash is caustic.",
        "Keep ash away from seedlings and seed beds."
    ],
    warningSigns: [
        "Leaf scorch or white crust on soil: too much ash. Water heavily and stop applying."
    ],
    references: [
        RecipeReference(
            sourceID: "osuAsh",
            supports: """
                Max 10 lb per 100 sq ft per year; acidic, low-potassium soils only; avoid acid-loving plants and pH \
                above 7; sieve 1/4–1/2 inch; apply to moist soil 2 weeks before planting; safety gear
                """
        ),
        RecipeReference(
            sourceID: "okstateAsh",
            supports: "About 6% K2O (3.6–8.9%); ECCE 20%; pH 11.6; high soluble salts; avoid near-neutral soil"
        )
    ],
    art: .pile,
    artLabel: "Ash"
)

private let bananaRecord = RecipeRecord(
    id: "banana",
    category: .fertiliser,
    recipeType: "compostInput",
    typeLabel: "Compost input",
    name: "Banana peels for compost",
    teaser: "Banana peels, knife, compost bin",
    gives: "Potassium-rich scraps",
    summary: "Chopped banana peels are a good compost or trench input. Peel ‘tea’ is not backed by studies.",
    difficulty: "Easy",
    prepTime: "5 min",
    readyIn: "With your compost",
    output: "Feeds your compost bin or trench",
    environment: "Any compost bin, worm bin (in moderation) or garden trench",
    evidence: .limited,
    evidenceNote: """
        Extension experts know of no studies on banana peels as a fertiliser and advise composting them. The \
        composting steps themselves are well established.
        """,
    purpose: "Recycles peels through compost, where their nutrients return to soil safely.",
    benefits: [
        "Peels are high in potassium, which returns to soil through finished compost"
    ],
    suitableFor: [
        "Any plant, through finished compost"
    ],
    notSuitableFor: [
        "Direct use as a soak or ‘tea’ on plants: not supported by research"
    ],
    role: "A compost ingredient, not a fertiliser on its own.",
    ingredients: [
        RecipeIngredient(name: "Banana peels", quantity: "As available", alternative: nil),
        RecipeIngredient(
            name: "Dry leaves or shredded cardboard",
            quantity: "At least the same volume as the peels",
            alternative: nil
        )
    ],
    equipment: [
        "Knife or scissors",
        "Compost bin or trench"
    ],
    beforeYouStart: [
        "There is no research showing banana peel water or ‘tea’ fertilises plants.",
        "Composting returns the peels’ potassium to soil without attracting pests.",
        "Peels attract fruit flies in worm bins; freeze them first or add sparingly."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Chop",
            title: "Chop the peels small",
            duration: "3 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Cut into 3–4 cm pieces"
            ],
            donts: [
                "Don’t add whole peels"
            ],
            why: "Small pieces break down faster (the MoHUA guide recommends chopping to 3–4 cm)."
        ),
        RecipeRecordStep(
            shortTitle: "Add",
            title: "Add to compost with browns",
            duration: "2 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Bury the pieces in your compost or worm bin",
                "Cover with at least as much dry leaf or cardboard"
            ],
            donts: [
                "Don’t leave peels exposed on top"
            ],
            why: "Covering with browns prevents flies and balances the wet peels."
        ),
        RecipeRecordStep(
            shortTitle: "Or bury",
            title: "Or bury in a trench",
            duration: "10 min",
            action: .mix,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Mix into soil at the bottom of a 30–40 cm trench",
                "Cover with at least 20 cm of soil"
            ],
            donts: [
                "Don’t bury close to plant roots"
            ],
            why: "A soil cover of 8 inches keeps animals and flies away while peels decompose."
        ),
        RecipeRecordStep(
            shortTitle: "Wait",
            title: "Use only finished compost",
            duration: "1–3 months",
            action: .rest,
            basis: .source,
            waitLabel: "Composting · 1–3 months",
            dos: [
                "Wait until the compost is dark and crumbly"
            ],
            donts: [
                "Don’t apply fresh peels to pots"
            ],
            why: "Unfinished material can harm roots and attract pests."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "leaf", text: "Use the finished compost, not the peels, on plants"),
        RecipeUsageLine(symbol: "square.stack.3d.up", text: "See the compost recipes for how much compost to use")
    ],
    storage: "Add peels the same day, or freeze them until you have a batch.",
    shelfLife: "Not applicable.",
    safety: [
        "Do not soak peels in sealed jars: they ferment, smell and attract flies.",
        "In worm bins, add banana peels sparingly; they cause fruit flies."
    ],
    warningSigns: [
        "Fruit flies around the bin: cover with more browns or freeze peels first."
    ],
    references: [
        RecipeReference(
            sourceID: "askExtBanana",
            supports: """
                No known studies on banana peels as fertiliser; peels are high in potassium; keep composting them; \
                test soil first
                """
        ),
        RecipeReference(
            sourceID: "unlTrench",
            supports: "Peelings can be trench composted; 12–15 inch trench; at least 8 inches of soil cover"
        ),
        RecipeReference(
            sourceID: "osuWorms",
            supports: "Banana peels and high-sugar scraps cause fruit flies; freeze first"
        ),
        RecipeReference(
            sourceID: "mohuaGuide",
            supports: "Chop waste to 3–4 cm and cover with browns (pp. 11–15, 44)"
        )
    ],
    art: .banana,
    artLabel: "Banana"
)

extension RecipeLibrary {
    /// Fertilisers, part 2, in Explore order.
    static let fertiliserPart2: [RecipeRecord] = [
        woodAshRecord,
        bananaRecord
    ]
}
