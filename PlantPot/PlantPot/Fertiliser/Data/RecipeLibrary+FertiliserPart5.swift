import Foundation

// MARK: - Fertilisers, part 5

private let panchagavyaRecord = RecipeRecord(
    id: "panchagavya",
    category: .fertiliser,
    recipeType: "fermentedPreparation",
    typeLabel: "Fermented preparation",
    name: "Panchagavya (home batch)",
    teaser: "Cow dung, urine, milk, curd, ghee",
    gives: "Traditional growth promoter",
    summary: "TNAU’s five-ingredient cow-product ferment at one-tenth scale, sprayed at 3%.",
    difficulty: "Advanced",
    prepTime: "30 min plus daily stirring",
    readyIn: "10 days",
    output: "About 1 litre",
    environment: "Shaded outdoor area with airflow; not indoors",
    evidence: .adapted,
    evidenceNote: """
        Ingredients, process and the 3% spray are from TNAU. Quantities are scaled to one-tenth for a home batch. Most \
        evidence comes from Indian organic-farming practice.
        """,
    purpose: "A traditional foliar spray and seed treatment used in Indian organic farming.",
    benefits: [
        "TNAU reports measurable nitrogen, phosphorus and potassium (around 200–230 ppm each)",
        "Used as a growth-promoting spray"
    ],
    suitableFor: [
        "Vegetables, flowers and fruit plants, as a dilute spray"
    ],
    notSuitableFor: [
        "Edible leaves within 2 weeks of harvest (precaution: it contains raw animal products)"
    ],
    role: "Supplementary growth promoter in low concentrations, not a complete fertiliser.",
    ingredients: [
        RecipeIngredient(name: "Fresh cow dung", quantity: "500 g", alternative: nil),
        RecipeIngredient(name: "Cow urine", quantity: "300 ml", alternative: nil),
        RecipeIngredient(name: "Cow milk, boiled and cooled", quantity: "200 ml", alternative: nil),
        RecipeIngredient(name: "Curd", quantity: "200 ml", alternative: nil),
        RecipeIngredient(name: "Ghee", quantity: "100 ml", alternative: nil)
    ],
    equipment: [
        "Wide container, 3–5 litres",
        "Stick for stirring",
        "Net or cloth cover",
        "Gloves",
        "Strainer",
        "Bottle that is not airtight"
    ],
    beforeYouStart: [
        "Prepare outdoors in shade; it smells strongly during fermentation.",
        "Use gloves and wash hands; dung and urine can carry pathogens.",
        "The quantities are TNAU’s 10-litre batch scaled to one-tenth."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Base",
            title: "Mix dung and ghee",
            duration: "10 min",
            action: .mix,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Mix 500 g dung with 100 ml ghee thoroughly",
                "Cover with a net or cloth"
            ],
            donts: [
                "Don’t use a closed lid"
            ],
            why: "TNAU starts by mixing dung and ghee and leaving it for 3 days."
        ),
        RecipeRecordStep(
            shortTitle: "Rest",
            title: "Leave it for 3 days",
            duration: "3 days",
            action: .rest,
            basis: .source,
            waitLabel: "Resting · 3 days",
            dos: [
                "Keep it in shade",
                "Stir once a day (practice)"
            ],
            donts: [
                "Don’t add the liquids yet"
            ],
            why: "The dung and ghee mix rests before the other ingredients go in."
        ),
        RecipeRecordStep(
            shortTitle: "Liquids",
            title: "Mix the liquids separately",
            duration: "5 min",
            action: .mix,
            basis: .source,
            waitLabel: nil,
            dos: [
                "On day 3, mix 300 ml urine, 200 ml cooled boiled milk and 200 ml curd"
            ],
            donts: [
                "Don’t use hot milk"
            ],
            why: "TNAU mixes urine, milk and curd separately before adding them."
        ),
        RecipeRecordStep(
            shortTitle: "Combine",
            title: "Combine everything",
            duration: "5 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Pour the liquid mix into the dung and ghee",
                "Stir well and cover with net"
            ],
            donts: [
                "Don’t seal the container"
            ],
            why: "The combined mix needs air while it ferments."
        ),
        RecipeRecordStep(
            shortTitle: "Ferment",
            title: "Stir twice a day for 7 days",
            duration: "7 days",
            action: .rest,
            basis: .source,
            waitLabel: "Fermenting · 7 days",
            dos: [
                "Stir morning and evening",
                "Keep covered with a net"
            ],
            donts: [
                "Don’t let rain or flies get in"
            ],
            why: "TNAU keeps the mix open for 7 days with stirring twice daily."
        ),
        RecipeRecordStep(
            shortTitle: "Filter",
            title: "Filter and bottle",
            duration: "10 min",
            action: .strain,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Strain through cloth into a bottle",
                "Shake the bottle every 3 days"
            ],
            donts: [
                "Don’t close the bottle airtight"
            ],
            why: "TNAU stores panchagavya in non-airtight containers and shakes it every 3 days."
        ),
        RecipeRecordStep(
            shortTitle: "Spray",
            title: "Dilute to 3% and spray",
            duration: "10 min",
            action: .apply,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Mix 30 ml in 1 litre of water",
                "Spray leaves in the early morning or evening"
            ],
            donts: [
                "Don’t use stronger than 3%",
                "Don’t spray edible leaves within 2 weeks of harvest (precaution)"
            ],
            why: "TNAU’s recommended foliar dose is 3%."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "drop", text: "30 ml per litre of water (3% spray)"),
        RecipeUsageLine(
            symbol: "calendar",
            text: "Before flowering: every 15 days, 2 sprays. At flowering: every 10 days, 2 sprays"
        ),
        RecipeUsageLine(symbol: "leaf", text: "Seeds can be soaked in the 3% solution for 20 minutes")
    ],
    storage: "Wide-mouthed, non-airtight container in shade; shake every 3 days.",
    shelfLife: "Not stated in the sources used; make small batches and use them within the season.",
    safety: [
        "Wear gloves; wash hands afterwards.",
        "Never use undiluted.",
        "Keep away from children and pets.",
        "Precaution: avoid spraying edible leaves close to harvest."
    ],
    warningSigns: [
        "Maggots or a putrid smell: discard and keep the cover tight next time."
    ],
    references: [
        RecipeReference(
            sourceID: "tnauInputs",
            supports: """
                Five ingredients and quantities for 10 litres; 3-day dung–ghee rest; liquids mixed separately; 7 days \
                open with twice-daily stirring; filter; non-airtight storage
                """
        ),
        RecipeReference(
            sourceID: "tnauPanchagavya",
            supports: "3% spray; spray intervals; 20-minute seed soak; nutrient table"
        )
    ],
    art: .wash,
    artLabel: "Panchagavya"
)

private let jeevamruthaRecord = RecipeRecord(
    id: "jeevamrutha",
    category: .fertiliser,
    recipeType: "fermentedPreparation",
    typeLabel: "Fermented preparation",
    name: "Jeevamrutha (home batch)",
    teaser: "Dung, urine, jaggery, gram flour, soil",
    gives: "Microbial soil drench",
    summary: "ICAR and TNAU’s dung–jaggery–pulse flour ferment, scaled to a 10-litre bucket.",
    difficulty: "Intermediate",
    prepTime: "20 min plus daily stirring",
    readyIn: "7 days",
    output: "About 10 litres",
    environment: "Shaded outdoor area; not indoors",
    evidence: .adapted,
    evidenceNote: """
        Ingredients and fermentation are from ICAR-CIARI and TNAU, scaled to one-twentieth. Neither source gives a \
        dose for pots, so the dose here is a home adaptation.
        """,
    purpose: "A soil drench meant to add microbial activity, used in natural farming.",
    benefits: [
        "Adds soil microbes and organic matter (natural-farming practice)"
    ],
    suitableFor: [
        "Vegetable beds and large pots, poured on the soil"
    ],
    notSuitableFor: [
        "Leaves",
        "Seedling trays",
        "Edible plants close to harvest (precaution)"
    ],
    role: "Microbial supplement. Nutrient content is low and not stated in the sources.",
    ingredients: [
        RecipeIngredient(name: "Fresh cow dung", quantity: "500 g", alternative: nil),
        RecipeIngredient(name: "Cow urine", quantity: "250–500 ml", alternative: nil),
        RecipeIngredient(name: "Jaggery", quantity: "100 g", alternative: "Old jaggery, as TNAU specifies"),
        RecipeIngredient(name: "Gram flour (besan)", quantity: "100 g", alternative: "Any pulse flour"),
        RecipeIngredient(name: "Live soil from under a tree", quantity: "1 handful (about 50 g)", alternative: nil),
        RecipeIngredient(name: "Water", quantity: "10 litres", alternative: nil)
    ],
    equipment: [
        "15 litre bucket",
        "Stick for stirring",
        "Cloth cover",
        "Gloves"
    ],
    beforeYouStart: [
        "The sources describe a 200-litre farm batch; this is one-twentieth of it.",
        "Neither source gives a pot dose; the feeding amount here is cautious and adapted.",
        "Use it within 10–12 days of making."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Dung",
            title: "Mix dung and urine in water",
            duration: "5 min",
            action: .mix,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Add 500 g dung and the urine to 10 litres of water",
                "Stir well"
            ],
            donts: [
                "Don’t use chlorinated water straight from the tap; let it stand a day"
            ],
            why: "Both sources start with dung and urine mixed in water."
        ),
        RecipeRecordStep(
            shortTitle: "Add",
            title: "Add jaggery, flour and soil",
            duration: "5 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Crumble in 100 g jaggery",
                "Add 100 g gram flour and a handful of live soil",
                "Stir clockwise"
            ],
            donts: [
                "Don’t use soil treated with chemicals"
            ],
            why: "Jaggery and flour feed the microbes; live soil brings them in."
        ),
        RecipeRecordStep(
            shortTitle: "Ferment",
            title: "Ferment in shade for 7 days",
            duration: "7 days",
            action: .rest,
            basis: .source,
            waitLabel: "Fermenting · 7 days",
            dos: [
                "Cover with cloth",
                "Stir for about 10 minutes twice a day"
            ],
            donts: [
                "Don’t keep it in sun",
                "Don’t seal it"
            ],
            why: "ICAR-CIARI ferments it 6–7 days in a cool shaded place with twice-daily stirring."
        ),
        RecipeRecordStep(
            shortTitle: "Drench",
            title: "Dilute and pour on soil",
            duration: "10 min",
            action: .apply,
            basis: .adapted,
            waitLabel: nil,
            dos: [
                "Mix 1 part with 10 parts water",
                "Pour about 250 ml around each pot"
            ],
            donts: [
                "Don’t spray on leaves",
                "Don’t use after 12 days"
            ],
            why: "No source gives a pot dose; dilute, occasional use is a cautious home adaptation."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "drop", text: "Dilute 1:10 and pour about 250 ml per pot (home adaptation)"),
        RecipeUsageLine(symbol: "calendar", text: "Every 2 weeks at most (home adaptation)"),
        RecipeUsageLine(symbol: "clock", text: "Use within 10–12 days of making")
    ],
    storage: "Covered bucket in shade.",
    shelfLife: "10–12 days (ICAR-CIARI).",
    safety: [
        "Wear gloves and wash hands.",
        "Make outdoors; it smells.",
        "Precaution: do not pour on edible leaves near harvest."
    ],
    warningSigns: [
        "Putrid smell or maggots: stir more often and keep covered."
    ],
    references: [
        RecipeReference(
            sourceID: "icarCiari",
            supports: """
                Ingredients for 200 litres; stirring; 6–7 days in shade with twice-daily stirring; shelf life 10–12 \
                days
                """
        ),
        RecipeReference(
            sourceID: "tnauInputs",
            supports: """
                Jivamirtham ingredients (10 kg dung, 10 L urine, 2 kg jaggery, 2 kg pulse flour, 1 kg live soil, 200 L \
                water); stir 3 times a day; 2–7 days
                """
        )
    ],
    art: .wash,
    artLabel: "Jeevamrutha"
)

extension RecipeLibrary {
    /// Fertilisers, part 5, in Explore order.
    static let fertiliserPart5: [RecipeRecord] = [
        panchagavyaRecord,
        jeevamruthaRecord
    ]
}
