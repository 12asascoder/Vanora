import Foundation

// MARK: - Compost, part 7

private let bokashiRecord = RecipeRecord(
    id: "bokashi",
    category: .compost,
    recipeType: "fermentation",
    typeLabel: "Fermented compost",
    name: "Bokashi bucket",
    teaser: "Bokashi bran, airtight bucket",
    gives: "Pre-compost for soil",
    summary: "Kitchen waste fermented with bokashi bran in an airtight bucket, then buried in soil.",
    difficulty: "Intermediate",
    prepTime: "5 min a day",
    readyIn: "About 2 weeks + 2–4 weeks in soil",
    output: "One bucket of fermented waste",
    environment: "Indoors or balcony, 18–29 °C",
    evidence: .established,
    evidenceNote: "Steps and timings from Washington State University Extension and SDSU.",
    purpose: "Ferments kitchen waste before burying it in soil, where it finishes breaking down.",
    benefits: [
        "Handles kitchen scraps indoors with little smell"
    ],
    suitableFor: [
        "Garden beds and large containers after burial"
    ],
    notSuitableFor: [
        "Surface application: fermented waste is acidic and must be buried"
    ],
    role: "Pre-compost; it must finish breaking down in soil before plants use it.",
    ingredients: [
        RecipeIngredient(name: "Kitchen scraps", quantity: "Daily", alternative: nil),
        RecipeIngredient(name: "Bokashi bran", quantity: "A handful per layer", alternative: nil)
    ],
    equipment: [
        "Airtight bokashi bucket with tap",
        "Masher or plate to press down",
        "Spade"
    ],
    beforeYouStart: [
        "Bokashi waste is not finished compost; it must be buried.",
        "Keep the bucket at 18–29 °C."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Layer",
            title: "Add scraps and bran",
            duration: "5 min a day",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Add chopped scraps",
                "Sprinkle a handful of bran",
                "Press down firmly"
            ],
            donts: [
                "Don’t leave the lid open"
            ],
            why: "Pressing removes air so fermentation, not rotting, happens."
        ),
        RecipeRecordStep(
            shortTitle: "Drain",
            title: "Drain liquid regularly",
            duration: "2 min",
            action: .strain,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Drain leachate every few days"
            ],
            donts: [
                "Don’t let liquid build up"
            ],
            why: "Liquid build-up causes bad smells."
        ),
        RecipeRecordStep(
            shortTitle: "Ferment",
            title: "Close for 2 weeks",
            duration: "2 weeks",
            action: .rest,
            basis: .source,
            waitLabel: "Fermenting · 2 weeks",
            dos: [
                "When full, close and leave about 2 weeks"
            ],
            donts: [
                "Don’t open it"
            ],
            why: "WSU and SDSU give about 2 weeks."
        ),
        RecipeRecordStep(
            shortTitle: "Bury",
            title: "Bury in soil",
            duration: "20 min",
            action: .mix,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Dig 20–30 cm deep",
                "Mix 2–3 cm layers with 2–3 times as much soil",
                "Cover"
            ],
            donts: [
                "Don’t spread it on the surface"
            ],
            why: "WSU says bury 8–12 inches and mix with soil."
        ),
        RecipeRecordStep(
            shortTitle: "Wait",
            title: "Wait before planting",
            duration: "2–4 weeks",
            action: .rest,
            basis: .source,
            waitLabel: "In soil · 2–4 weeks",
            dos: [
                "Wait at least 2 weeks, ideally 3–4 (4+ in containers)"
            ],
            donts: [
                "Don’t plant into it straight away"
            ],
            why: "Fermented waste is acidic and needs time in soil."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "leaf", text: "Plant into the area after 2–4 weeks (4+ weeks in containers)")
    ],
    storage: "Sealed bucket until buried.",
    shelfLife: "Bury within a few weeks of fermenting (practical).",
    safety: [
        "Never apply on the surface.",
        "Wait before planting."
    ],
    warningSigns: [
        "Rotten (not sour) smell or black mould: too much air or liquid; drain and press."
    ],
    references: [
        RecipeReference(
            sourceID: "wsuBokashi",
            supports: """
                Handful of bran per layer, press, drain; 2 weeks; bury 8–12 inches mixed with 2–3× soil; wait 2–4 \
                weeks (4+ for containers); 65–85°F; never surface-apply
                """
        ),
        RecipeReference(
            sourceID: "sdsuBasics",
            supports: "Bokashi sealed about 2 weeks"
        )
    ],
    art: .pile,
    artLabel: "Bokashi"
)

extension RecipeLibrary {
    /// Compost, part 7, in Explore order.
    static let compostPart7: [RecipeRecord] = [
        bokashiRecord
    ]
}
