import Foundation

// MARK: - Compost, part 3

private let hotCompostRecord = RecipeRecord(
    id: "hotCompost",
    category: .compost,
    recipeType: "hotCompost",
    typeLabel: "Garden compost",
    name: "Hot compost pile",
    teaser: "Greens, browns, 1 m pile, thermometer",
    gives: "Fast, weed-free compost",
    summary: "A cubic-metre pile of balanced greens and browns, turned when it cools, that heats to 55–60 °C.",
    difficulty: "Advanced",
    prepTime: "2–3 hours to build",
    readyIn: "2–3 months",
    output: "Several wheelbarrows of compost",
    environment: "Garden or yard with space for a 1 m pile",
    evidence: .established,
    evidenceNote: "Size, ratios, temperatures and timing from Oregon State, SDSU, UConn and FAO.",
    purpose: "Makes compost quickly and heats enough to kill most weed seeds and pathogens.",
    benefits: [
        "Faster compost",
        "Heat reduces weed seeds and pathogens when done correctly"
    ],
    suitableFor: [
        "All beds and pots once cured"
    ],
    notSuitableFor: [
        "Not practical on small balconies (needs about 1 cubic metre)"
    ],
    role: "Soil conditioner.",
    ingredients: [
        RecipeIngredient(
            name: "Greens",
            quantity: "About half the pile: kitchen scraps, fresh grass, green trimmings",
            alternative: nil
        ),
        RecipeIngredient(
            name: "Browns",
            quantity: "Dry leaves, straw, shredded cardboard: equal to the greens, up to twice as much",
            alternative: nil
        ),
        RecipeIngredient(name: "Water", quantity: "Enough to feel like a wrung-out sponge", alternative: nil)
    ],
    equipment: [
        "Space about 1 × 1 × 1 m",
        "Garden fork",
        "Compost thermometer",
        "Hose or watering can",
        "Tarp"
    ],
    beforeYouStart: [
        "A smaller pile cannot hold heat: build at least about 1 cubic metre at once.",
        "Do not add meat, dairy, oils, pet waste or diseased plants.",
        "Check temperature with a thermometer."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Gather",
            title: "Collect enough material",
            duration: "1–2 weeks",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Save greens and browns until you have about 1 cubic metre",
                "Shred large pieces"
            ],
            donts: [
                "Don’t start with a small pile"
            ],
            why: "Oregon State says a hot pile needs about a cubic yard to heat."
        ),
        RecipeRecordStep(
            shortTitle: "Build",
            title: "Build the pile in layers",
            duration: "2 hours",
            action: .mix,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Mix equal parts greens and browns (up to 2 browns : 1 green)",
                "Water each layer"
            ],
            donts: [
                "Don’t make it soggy"
            ],
            why: "Balanced carbon and nitrogen (about 30:1) and 50–60% moisture let microbes heat the pile."
        ),
        RecipeRecordStep(
            shortTitle: "Heat",
            title: "Let it heat up",
            duration: "3–5 days",
            action: .rest,
            basis: .source,
            waitLabel: "Heating · 3–5 days",
            dos: [
                "Check temperature daily; aim for 55–60 °C in the centre",
                "Keep it at that heat at least 3 days"
            ],
            donts: [
                "Don’t let it dry out"
            ],
            why: "SDSU recommends 140 °F (60 °C) for 3 days; Oregon State aims for 135 °F."
        ),
        RecipeRecordStep(
            shortTitle: "Turn",
            title: "Turn when it cools",
            duration: "1 hour",
            action: .mix,
            basis: .source,
            waitLabel: nil,
            dos: [
                "When the temperature drops (every 5–10 days), restack outside to inside",
                "Add water if dry"
            ],
            donts: [
                "Don’t leave cool outer layers unturned"
            ],
            why: "Turning brings outer material into the hot centre so all of it heats."
        ),
        RecipeRecordStep(
            shortTitle: "Repeat",
            title: "Repeat heating and turning",
            duration: "About 1 month",
            action: .rest,
            basis: .source,
            waitLabel: "Turning · about 1 month",
            dos: [
                "Repeat until the pile no longer heats after turning"
            ],
            donts: [
                "Don’t add fresh material now"
            ],
            why: "When it stops reheating, the active phase is over."
        ),
        RecipeRecordStep(
            shortTitle: "Cure",
            title: "Cure for 4–6 weeks",
            duration: "4–6 weeks",
            action: .rest,
            basis: .source,
            waitLabel: "Curing · 4–6 weeks",
            dos: [
                "Leave the pile covered and slightly moist"
            ],
            donts: [
                "Don’t use it before curing"
            ],
            why: "Curing finishes breakdown so the compost is safe for roots."
        ),
        RecipeRecordStep(
            shortTitle: "Use",
            title: "Sieve and use",
            duration: "1 hour",
            action: .strain,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Sieve and return lumps to a new pile"
            ],
            donts: [
                "Don’t use if it still smells or is warm"
            ],
            why: "Ready when dark brown, crumbly and earthy-smelling, with the original scraps no longer visible."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "leaf", text: "Mix 1 part with 2–3 parts soil for pots (home adaptation)"),
        RecipeUsageLine(symbol: "square.stack.3d.up", text: "Spread 2–5 cm on beds (home adaptation)")
    ],
    storage: "Covered pile or bags.",
    shelfLife: "Several months (practical guidance).",
    safety: [
        "Use a thermometer; if it never reaches 55 °C, treat it as cold compost (pathogens may survive).",
        "Wear gloves; wash hands.",
        "No meat, dairy, pet waste or diseased plants."
    ],
    warningSigns: [
        "Ammonia smell: too many greens. Add browns.",
        "No heat: too small, dry or low in greens."
    ],
    references: [
        RecipeReference(
            sourceID: "osuSystems",
            supports: """
                Hot composting: about 1 cubic yard, equal greens and browns, restack when it cools (5–10 days), about \
                135°F, about a month plus 4–6 weeks curing
                """
        ),
        RecipeReference(
            sourceID: "sdsuBasics",
            supports: "Brown:green 1:1 to 2:1; 140°F for 3 days then turn; what not to compost"
        ),
        RecipeReference(
            sourceID: "uconnSafety",
            supports: "Compost should reach 130–140°F; piles should be at least 27 cubic feet"
        ),
        RecipeReference(
            sourceID: "faoComposting",
            supports: "Berkley rapid method: C:N 30:1, pile at least 90 cm, about 50% moisture"
        )
    ],
    art: .pile,
    artLabel: "Hot pile"
)

private let coldCompostRecord = RecipeRecord(
    id: "coldCompost",
    category: .compost,
    recipeType: "coldCompost",
    typeLabel: "Garden compost",
    name: "Cold, low-fuss garden compost",
    teaser: "Garden trimmings, leaves, a corner",
    gives: "Slow, easy compost",
    summary: "Pile garden trimmings and leaves in a corner and let time do the work, about a year.",
    difficulty: "Easy",
    prepTime: "As you go",
    readyIn: "About 1 year",
    output: "Depends on how much you pile",
    environment: "Garden corner or bin",
    evidence: .established,
    evidenceNote: "Oregon State describes low-fuss composting and its limits.",
    purpose: "An easy way to recycle garden waste without turning.",
    benefits: [
        "Organic matter for beds",
        "Very little work"
    ],
    suitableFor: [
        "Garden beds and mulching"
    ],
    notSuitableFor: [
        "Use with seed-raising mixes (weed seeds can survive)"
    ],
    role: "Soil conditioner.",
    ingredients: [
        RecipeIngredient(name: "Garden trimmings and leaves", quantity: "As available", alternative: nil),
        RecipeIngredient(name: "Raw kitchen scraps", quantity: "Optional, buried in the middle", alternative: nil)
    ],
    equipment: [
        "Bin, wire enclosure or corner",
        "Garden fork"
    ],
    beforeYouStart: [
        "It does not get hot, so weed seeds and plant diseases can survive.",
        "Leave out diseased plants and seeding weeds."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Site",
            title: "Choose a corner",
            duration: "10 min",
            action: .gather,
            basis: .practice,
            waitLabel: nil,
            dos: [
                "Pick a shaded, well-drained spot"
            ],
            donts: [
                "Don’t place it against a wooden wall"
            ],
            why: "Shade keeps moisture steady."
        ),
        RecipeRecordStep(
            shortTitle: "Pile",
            title: "Pile material as you go",
            duration: "Ongoing",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Add trimmings and leaves",
                "Bury kitchen scraps in the middle"
            ],
            donts: [
                "Don’t add diseased plants or seeding weeds"
            ],
            why: "Low-fuss piles are built up over time."
        ),
        RecipeRecordStep(
            shortTitle: "Wait",
            title: "Leave it about a year",
            duration: "About 1 year",
            action: .rest,
            basis: .source,
            waitLabel: "Composting · about 1 year",
            dos: [
                "Water in very dry weather"
            ],
            donts: [
                "Don’t expect it to heat up"
            ],
            why: "Oregon State estimates about a year for low-fuss compost."
        ),
        RecipeRecordStep(
            shortTitle: "Harvest",
            title: "Take from the bottom",
            duration: "30 min",
            action: .strain,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Fork out finished compost from the base",
                "Return unfinished material to the top"
            ],
            donts: [
                "Don’t use unfinished material in pots"
            ],
            why: "Ready when dark brown, crumbly and earthy-smelling, with the original scraps no longer visible."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "leaf", text: "Spread 2–5 cm on beds or use as mulch (home adaptation)")
    ],
    storage: "In the pile or covered bags.",
    shelfLife: "Several months (practical guidance).",
    safety: [
        "Weed seeds and pathogens may survive: avoid diseased material.",
        "Wear gloves."
    ],
    warningSigns: [
        "Very dry and unchanged: water it."
    ],
    references: [
        RecipeReference(
            sourceID: "osuSystems",
            supports: "Low-fuss composting takes about a year; add-as-you-go does not kill pathogens or seeds"
        )
    ],
    art: .leaves,
    artLabel: "Cold compost"
)

extension RecipeLibrary {
    /// Compost, part 3, in Explore order.
    static let compostPart3: [RecipeRecord] = [
        hotCompostRecord,
        coldCompostRecord
    ]
}
