import Foundation

// MARK: - Fertilisers, part 4

private let compostTeaRecord = RecipeRecord(
    id: "compostTea",
    category: .fertiliser,
    recipeType: "liquidFeed",
    typeLabel: "Liquid feed",
    name: "Compost tea (steeped)",
    teaser: "Finished compost, cloth bag, bucket",
    gives: "Gentle liquid feed",
    summary: "Finished compost steeped in plain water, diluted to the colour of weak tea, for ornamental plants.",
    difficulty: "Easy",
    prepTime: "15 min",
    readyIn: "1–3 days",
    output: "About 5 litres before diluting",
    environment: "Shaded outdoor spot or balcony",
    evidence: .adapted,
    evidenceNote: """
        UConn Extension describes steeping mature compost in unheated water and warns about pathogens. The amounts and \
        steeping time here are a home adaptation.
        """,
    purpose: "A gentle liquid feed for flowers and ornamental plants.",
    benefits: [
        "Carries soluble nutrients from finished compost to plants in liquid form"
    ],
    suitableFor: [
        "Flowers, ornamental shrubs and houseplants, on the soil"
    ],
    notSuitableFor: [
        "Edible plants and leafy greens, especially near harvest (UConn food-safety advice)"
    ],
    role: "Supplementary feed. Its nutrient content varies and is not a complete fertiliser.",
    ingredients: [
        RecipeIngredient(
            name: "Mature, finished compost",
            quantity: "1 litre (about 4 cups)",
            alternative: "Finished vermicompost"
        ),
        RecipeIngredient(name: "Unchlorinated or rested tap water", quantity: "5 litres", alternative: nil)
    ],
    equipment: [
        "10 litre bucket",
        "Cloth or jute bag",
        "Stick for stirring",
        "Watering can"
    ],
    beforeYouStart: [
        "Use only fully finished compost: dark, crumbly and earthy-smelling.",
        "Do not add molasses, sugar or kelp: UConn notes these can feed Salmonella and E. coli.",
        "UConn advises using compost tea on non-edible plants."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Bag",
            title: "Bag the compost",
            duration: "5 min",
            action: .gather,
            basis: .practice,
            waitLabel: nil,
            dos: [
                "Put 1 litre of finished compost into a cloth bag",
                "Tie the top"
            ],
            donts: [
                "Don’t use half-made compost or fresh manure"
            ],
            why: "The bag keeps solids out so the tea pours cleanly."
        ),
        RecipeRecordStep(
            shortTitle: "Steep",
            title: "Steep in plain water",
            duration: "2 min",
            action: .mix,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Hang the bag in 5 litres of unheated water",
                "Cover the bucket loosely"
            ],
            donts: [
                "Don’t add molasses, jaggery or kelp",
                "Don’t heat the water"
            ],
            why: "UConn describes steeping mature compost in unheated water without additives."
        ),
        RecipeRecordStep(
            shortTitle: "Wait",
            title: "Leave for 1 to 3 days",
            duration: "1–3 days",
            action: .rest,
            basis: .adapted,
            waitLabel: "Steeping · 1–3 days",
            dos: [
                "Keep it in shade",
                "Stir once a day"
            ],
            donts: [
                "Don’t leave it longer than 3 days"
            ],
            why: "A short steep in the shade limits bad smells; the timing is a home adaptation."
        ),
        RecipeRecordStep(
            shortTitle: "Dilute",
            title: "Dilute to weak-tea colour",
            duration: "5 min",
            action: .strain,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Lift out the bag and squeeze it",
                "Add water until it looks like weak tea"
            ],
            donts: [
                "Don’t use it dark and undiluted"
            ],
            why: "UConn describes diluting the steeped liquid to the colour of tea before use."
        ),
        RecipeRecordStep(
            shortTitle: "Feed",
            title: "Pour on ornamental plants",
            duration: "5 min",
            action: .apply,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Water it onto the soil of flowers and ornamentals",
                "Return the spent compost to a bed"
            ],
            donts: [
                "Don’t use on vegetables or herbs you eat",
                "Don’t store leftovers"
            ],
            why: "Pathogen risk is the reason UConn limits compost tea to non-edible plants."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "drop", text: "Pour diluted tea on the soil of flowers and ornamentals"),
        RecipeUsageLine(symbol: "calendar", text: "Every 2–3 weeks in the growing season (home adaptation)"),
        RecipeUsageLine(symbol: "exclamationmark.triangle", text: "Use the same day it is diluted")
    ],
    storage: "Do not store; make only what you need.",
    shelfLife: "Use the same day after diluting (practical guidance).",
    safety: [
        "Use only on non-edible plants (UConn).",
        "Never add molasses, sugar or kelp.",
        "Wash hands after handling compost and tea."
    ],
    warningSigns: [
        "Rotten or sour smell: discard on a compost pile and start with less time."
    ],
    references: [
        RecipeReference(
            sourceID: "uconnSafety",
            supports: """
                Steep mature compost in unheated water, dilute to tea colour; molasses and kelp can promote pathogens; \
                use on non-edibles; compost should reach 130–140°F
                """
        )
    ],
    art: .wash,
    artLabel: "Compost tea"
)

private let leachateRecord = RecipeRecord(
    id: "leachate",
    category: .fertiliser,
    recipeType: "liquidFeed",
    typeLabel: "Liquid feed",
    name: "Compost leachate, diluted",
    teaser: "Drained bin liquid, can, water",
    gives: "Liquid by-product",
    summary: "The liquid that drains from a home composter, diluted at least 1 to 3 and poured on soil.",
    difficulty: "Easy",
    prepTime: "5 min",
    readyIn: "As it drains",
    output: "Depends on your bin",
    environment: "Under a pot, drum or bin composter",
    evidence: .established,
    evidenceNote: "The MoHUA home guidebook gives the dilution for composter leachate.",
    purpose: "Uses the liquid from your composter instead of throwing it away.",
    benefits: [
        "Returns some dissolved nutrients from the composting waste to the soil"
    ],
    suitableFor: [
        "Garden beds and large pots, on the soil"
    ],
    notSuitableFor: [
        "Leaves and seedlings",
        "Edible plants close to harvest (precaution)"
    ],
    role: "Supplementary by-product, not a fertiliser of known strength.",
    ingredients: [
        RecipeIngredient(name: "Leachate from your composter", quantity: "1 part", alternative: nil),
        RecipeIngredient(name: "Water", quantity: "At least 3 parts", alternative: nil)
    ],
    equipment: [
        "Container under the composter",
        "Watering can"
    ],
    beforeYouStart: [
        "Leachate is strong; never use it undiluted.",
        "A lot of leachate means the composter is too wet: add dry leaves or sawdust.",
        "This dilution is for pot, drum and pipe composters, not bokashi."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Collect",
            title: "Collect the drained liquid",
            duration: "Daily",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Keep a container under the drain hole or tap",
                "Empty it every day or two"
            ],
            donts: [
                "Don’t let it overflow or stand for days"
            ],
            why: "The MoHUA guide uses a leachate container under the composter."
        ),
        RecipeRecordStep(
            shortTitle: "Dilute",
            title: "Dilute at least 1 to 3",
            duration: "2 min",
            action: .mix,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Mix 1 cup of leachate with at least 3 cups of water"
            ],
            donts: [
                "Don’t use it neat"
            ],
            why: "The guidebook says leachate must be diluted at least 1:3 before use."
        ),
        RecipeRecordStep(
            shortTitle: "Feed",
            title: "Pour on the soil",
            duration: "5 min",
            action: .apply,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Pour around the base of plants on moist soil"
            ],
            donts: [
                "Don’t spray on leaves"
            ],
            why: "Diluted on soil, it adds nutrients without burning roots."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "drop", text: "1 part leachate to at least 3 parts water"),
        RecipeUsageLine(symbol: "leaf", text: "Pour on moist soil around plants"),
        RecipeUsageLine(
            symbol: "calendar",
            text: "Whenever you collect it, up to once a week per pot (home adaptation)"
        )
    ],
    storage: "Use promptly; keep covered if you must hold it.",
    shelfLife: "Use within a day or two (practical guidance).",
    safety: [
        "Always dilute at least 1:3.",
        "Do not spray on leaves.",
        "Wash hands after handling; it comes from rotting waste."
    ],
    warningSigns: [
        "Lots of foul-smelling liquid: the composter is too wet. Add browns and turn it."
    ],
    references: [
        RecipeReference(
            sourceID: "mohuaGuide",
            supports: """
                Leachate container under pot, drum and pipe composters; dilute leachate at least 1:3 (pp. 11–29, \
                44–46)
                """
        )
    ],
    art: .wash,
    artLabel: "Leachate"
)

extension RecipeLibrary {
    /// Fertilisers, part 4, in Explore order.
    static let fertiliserPart4: [RecipeRecord] = [
        compostTeaRecord,
        leachateRecord
    ]
}
