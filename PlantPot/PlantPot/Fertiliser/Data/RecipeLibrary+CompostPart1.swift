import Foundation

// MARK: - Compost, part 1

private let compostRecord = RecipeRecord(
    id: "compost",
    category: .compost,
    recipeType: "aerobicCompost",
    typeLabel: "Kitchen compost",
    name: "Kitchen compost in pots",
    teaser: "Veg peels, dry leaves, 3 clay pots",
    gives: "Rich soil conditioner",
    summary: "The MoHUA three-pot method: fill one pot with chopped scraps and browns, then let it mature.",
    difficulty: "Easy",
    prepTime: "1 hour to set up",
    readyIn: "45–60 days",
    output: "Fills a 20 litre pot every 20–30 days",
    environment: "Balcony, terrace or yard, shaded and off the floor",
    evidence: .established,
    evidenceNote: "Method, pot size, holes, ratios and timing are from the Government of India MoHUA guidebook.",
    purpose: "Turns daily kitchen waste into compost on a balcony.",
    benefits: [
        "Adds organic matter that improves soil structure and water holding",
        "Supplies slowly released nutrients"
    ],
    suitableFor: [
        "All pots and beds once finished"
    ],
    notSuitableFor: [
        "Seedlings in unfinished compost: wait until it is mature"
    ],
    role: "Soil conditioner with modest nutrients; not a complete fertiliser on its own.",
    ingredients: [
        RecipeIngredient(
            name: "Raw fruit and vegetable scraps",
            quantity: "Daily kitchen waste, chopped to 3–4 cm",
            alternative: nil
        ),
        RecipeIngredient(
            name: "Dry leaves, sawdust or cocopeat",
            quantity: "At least half the volume of food waste",
            alternative: nil
        ),
        RecipeIngredient(
            name: "Finished compost or garden soil",
            quantity: "2 handfuls to start",
            alternative: "Compost accelerator"
        )
    ],
    equipment: [
        "3 clay pots of about 20 litres",
        "Drill or nail for holes",
        "Stand at least 30 cm high",
        "Tray or container for leachate",
        "Small rake or stick",
        "Lid or cloth for each pot"
    ],
    beforeYouStart: [
        "Only raw plant scraps: no meat, fish, dairy, oil, cooked food or citrus.",
        "Keep a bag of dry leaves next to the pots; every addition needs browns.",
        "Squeeze test: a handful should give 1–2 drops of water, no more."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Prepare",
            title: "Drill holes and set up the pots",
            duration: "45 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Make about 8 small holes (3 mm) around the top half of each pot",
                "Make one drain hole in the bottom",
                "Place on a stand with a tray below"
            ],
            donts: [
                "Don’t place pots directly on the floor"
            ],
            why: "Holes let air in and liquid out; the stand allows drainage and airflow."
        ),
        RecipeRecordStep(
            shortTitle: "Base",
            title: "Lay a bed of browns",
            duration: "5 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Put a 5 cm layer of dry leaves or cocopeat in pot 1",
                "Add 2 handfuls of soil or compost"
            ],
            donts: [
                "Don’t start with wet scraps at the bottom"
            ],
            why: "A dry base absorbs liquid; soil or compost brings in microbes."
        ),
        RecipeRecordStep(
            shortTitle: "Add",
            title: "Add scraps with browns daily",
            duration: "5 min a day",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Chop scraps to 3–4 cm",
                "Cover each addition with at least half its volume of browns"
            ],
            donts: [
                "Don’t add meat, dairy, oil, cooked food or citrus"
            ],
            why: "Small pieces break down faster; browns balance moisture and prevent smells."
        ),
        RecipeRecordStep(
            shortTitle: "Turn",
            title: "Turn every 4–5 days",
            duration: "20–30 days",
            action: .mix,
            basis: .source,
            waitLabel: "Filling pot 1 · 20–30 days",
            dos: [
                "Mix the contents with a stick every 4–5 days",
                "Keep the lid on"
            ],
            donts: [
                "Don’t let it get soggy"
            ],
            why: "Turning lets air in so aerobic microbes keep working."
        ),
        RecipeRecordStep(
            shortTitle: "Mature",
            title: "Let the full pot mature",
            duration: "About 30 days",
            action: .rest,
            basis: .source,
            waitLabel: "Maturing · about 30 days",
            dos: [
                "When pot 1 is full, start pot 2",
                "Move older compost to pot 3 to finish"
            ],
            donts: [
                "Don’t add fresh scraps to the maturing pot"
            ],
            why: "The guide finishes compost in a separate pot while you keep filling another."
        ),
        RecipeRecordStep(
            shortTitle: "Harvest",
            title: "Dry, sieve and use",
            duration: "30 min",
            action: .strain,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Check that it is dark, crumbly and earthy",
                "Dry in shade and sieve"
            ],
            donts: [
                "Don’t use it while it still smells or shows scraps"
            ],
            why: "Ready when dark brown, crumbly and earthy-smelling, with the original scraps no longer visible."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "leaf", text: "Mix 1 part compost with 2–3 parts soil for potting (home adaptation)"),
        RecipeUsageLine(
            symbol: "square.stack.3d.up",
            text: "Spread 2–3 cm on top of existing pots as a top-dressing (home adaptation)"
        ),
        RecipeUsageLine(symbol: "calendar", text: "Top up pots every 2–3 months")
    ],
    storage: "Dry in shade and store in a covered bag or bin.",
    shelfLife: "Several months if kept slightly moist and covered (practical guidance).",
    safety: [
        "Never apply unfinished compost to plants.",
        "Keep meat, dairy, oil and pet waste out: they attract pests and pathogens.",
        "Wash hands after handling compost."
    ],
    warningSigns: [
        "Rotten smell: too wet. Add browns and turn.",
        "Maggots or flies: scraps exposed. Cover with browns and keep the lid on.",
        "No breakdown: too dry. Sprinkle water and mix."
    ],
    references: [
        RecipeReference(
            sourceID: "mohuaGuide",
            supports: """
                Pot composting: 20 L pots, holes, stand, leachate tray, chopping to 3–4 cm, browns, turning every 4–5 \
                days, filling in 20–30 days, ready in 45–60 days; squeeze test; readiness signs (pp. 6–15, 44–46)
                """
        )
    ],
    art: .pile,
    artLabel: "Compost"
)

private let drumCompostRecord = RecipeRecord(
    id: "drumCompost",
    category: .compost,
    recipeType: "aerobicCompost",
    typeLabel: "Kitchen compost",
    name: "Drum or bin composter",
    teaser: "Large drum, scraps, dry leaves",
    gives: "Rich soil conditioner",
    summary: "An 80–200 litre perforated drum filled with scraps and browns, turned regularly.",
    difficulty: "Intermediate",
    prepTime: "1–2 hours to set up",
    readyIn: "About 60 days after the last addition",
    output: "Larger batches for families or terraces",
    environment: "Yard, terrace or society compound; shaded",
    evidence: .established,
    evidenceNote: """
        Set-up and process are from the MoHUA guidebook; Oregon State notes add-as-you-go bins are slow and do not \
        reliably kill pathogens.
        """,
    purpose: "Handles more kitchen waste than pots.",
    benefits: [
        "Organic matter for soil",
        "Handles a family’s daily scraps"
    ],
    suitableFor: [
        "All plants once finished"
    ],
    notSuitableFor: [
        "Plants given unfinished material"
    ],
    role: "Soil conditioner with modest nutrients.",
    ingredients: [
        RecipeIngredient(
            name: "Raw fruit and vegetable scraps",
            quantity: "Daily, chopped to 3–4 cm",
            alternative: nil
        ),
        RecipeIngredient(
            name: "Dry leaves, sawdust or cocopeat",
            quantity: "At least half the volume of food waste",
            alternative: nil
        ),
        RecipeIngredient(name: "Compost or soil", quantity: "1 shovelful to start", alternative: "Compost accelerator")
    ],
    equipment: [
        "Drum of 80–200 litres with lid",
        "Drill",
        "Tap or tray for leachate",
        "Bricks for a stand",
        "Rake or aerator stick"
    ],
    beforeYouStart: [
        "Same rules as pot compost: raw plant scraps and plenty of browns.",
        "Add-as-you-go compost does not get hot enough to kill weed seeds or disease."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Drill",
            title: "Drill air holes",
            duration: "1 hour",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Drill holes 10–15 cm apart all around the drum",
                "Fit a tap or drain hole at the bottom"
            ],
            donts: [
                "Don’t leave the drum without drainage"
            ],
            why: "Air holes keep the compost aerobic; the tap drains leachate."
        ),
        RecipeRecordStep(
            shortTitle: "Base",
            title: "Raise and line the drum",
            duration: "10 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Set it on bricks",
                "Add a 10 cm layer of browns and a shovel of soil"
            ],
            donts: [
                "Don’t place it in full sun"
            ],
            why: "Raising the drum helps drainage."
        ),
        RecipeRecordStep(
            shortTitle: "Fill",
            title: "Add scraps and browns daily",
            duration: "5 min a day",
            action: .gather,
            basis: .source,
            waitLabel: "Filling · several weeks",
            dos: [
                "Chop scraps and cover each layer with browns",
                "Mix in the new layer"
            ],
            donts: [
                "Don’t add meat, dairy, oil or cooked food"
            ],
            why: "Mixing each layer prevents wet pockets and smells."
        ),
        RecipeRecordStep(
            shortTitle: "Turn",
            title: "Turn or stir often",
            duration: "5 min",
            action: .mix,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Turn or roll daily if it is a rotating drum, otherwise stir every few days"
            ],
            donts: [
                "Don’t let it compact"
            ],
            why: "MoHUA recommends turning daily for drum composters."
        ),
        RecipeRecordStep(
            shortTitle: "Cure",
            title: "Stop adding and let it cure",
            duration: "About 60 days",
            action: .rest,
            basis: .source,
            waitLabel: "Curing · about 60 days",
            dos: [
                "Once full, stop adding and keep it moist"
            ],
            donts: [
                "Don’t harvest early"
            ],
            why: "Composting finishes after the last fresh scraps go in."
        ),
        RecipeRecordStep(
            shortTitle: "Harvest",
            title: "Harvest and sieve",
            duration: "30 min",
            action: .strain,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Empty, dry in shade and sieve",
                "Return lumps to the next batch"
            ],
            donts: [
                "Don’t use if it smells or shows scraps"
            ],
            why: "Ready when dark brown, crumbly and earthy-smelling, with the original scraps no longer visible."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "leaf", text: "Mix 1 part compost with 2–3 parts soil (home adaptation)"),
        RecipeUsageLine(symbol: "square.stack.3d.up", text: "Top-dress pots and beds with 2–3 cm (home adaptation)")
    ],
    storage: "Covered and slightly moist.",
    shelfLife: "Several months (practical guidance).",
    safety: [
        "Do not use unfinished compost.",
        "Do not compost diseased plants: this method does not heat enough.",
        "Wash hands after handling."
    ],
    warningSigns: [
        "Smell or flies: add browns and turn.",
        "Dry and slow: add water."
    ],
    references: [
        RecipeReference(
            sourceID: "mohuaGuide",
            supports: """
                Drum composter 80–200 L; holes 10–15 cm apart; leachate tap; turn daily; readiness about 60 days (pp. \
                17–22, 44–46)
                """
        ),
        RecipeReference(
            sourceID: "osuSystems",
            supports: "Add-as-you-go composting is slow and doesn’t reliably kill pathogens or weed seeds"
        )
    ],
    art: .pile,
    artLabel: "Drum"
)

extension RecipeLibrary {
    /// Compost, part 1, in Explore order.
    static let compostPart1: [RecipeRecord] = [
        compostRecord,
        drumCompostRecord
    ]
}
