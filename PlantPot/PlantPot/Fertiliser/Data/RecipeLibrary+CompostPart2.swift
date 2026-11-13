import Foundation

// MARK: - Compost, part 2

private let pipeCompostRecord = RecipeRecord(
    id: "pipeCompost",
    category: .compost,
    recipeType: "aerobicCompost",
    typeLabel: "Garden compost",
    name: "Pipe composting",
    teaser: "PVC pipe, scraps, dry leaves",
    gives: "Compost in the bed",
    summary: "A perforated pipe sunk into a bed: fill with scraps and browns, then compost in place.",
    difficulty: "Intermediate",
    prepTime: "1 hour",
    readyIn: "2–3 months",
    output: "Compost in a small area of the garden bed",
    environment: "Garden bed or ground with soil",
    evidence: .established,
    evidenceNote: "Pipe size, holes and timing are from the MoHUA guidebook.",
    purpose: "Composts scraps directly in a garden bed.",
    benefits: [
        "Improves soil around the pipe",
        "Uses little space"
    ],
    suitableFor: [
        "Garden beds"
    ],
    notSuitableFor: [
        "Balconies without soil"
    ],
    role: "Soil conditioner.",
    ingredients: [
        RecipeIngredient(name: "Raw fruit and vegetable scraps", quantity: "Daily", alternative: nil),
        RecipeIngredient(name: "Dry leaves or sawdust", quantity: "Equal volume to scraps (1:1)", alternative: nil)
    ],
    equipment: [
        "PVC pipe, 180 cm × 15–25 cm",
        "Drill with 5 mm bit",
        "Cap or cover",
        "Spade"
    ],
    beforeYouStart: [
        "Use two pipes so one can mature while you fill the other.",
        "Keep the top covered against rain and flies."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Drill",
            title: "Drill holes in the pipe",
            duration: "30 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Drill 5 mm holes all around the lower part of the pipe"
            ],
            donts: [
                "Don’t drill the part that stays above ground"
            ],
            why: "Holes let microbes and worms move between soil and waste."
        ),
        RecipeRecordStep(
            shortTitle: "Sink",
            title: "Sink the pipe 30 cm",
            duration: "20 min",
            action: .gather,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Dig a 30 cm hole and stand the pipe in it",
                "Firm the soil around"
            ],
            donts: [
                "Don’t put it in a waterlogged spot"
            ],
            why: "Sinking it lets soil life enter from below."
        ),
        RecipeRecordStep(
            shortTitle: "Fill",
            title: "Add scraps and browns 1 to 1",
            duration: "5 min a day",
            action: .gather,
            basis: .source,
            waitLabel: "Filling · about 2 weeks",
            dos: [
                "Add scraps with an equal amount of browns",
                "Cover the top"
            ],
            donts: [
                "Don’t add meat, dairy, oil or cooked food"
            ],
            why: "Equal browns keep the pipe from getting wet and smelly."
        ),
        RecipeRecordStep(
            shortTitle: "Mature",
            title: "Close and leave it",
            duration: "2–3 months",
            action: .rest,
            basis: .source,
            waitLabel: "Maturing · 2–3 months",
            dos: [
                "Cap the full pipe and start the second one"
            ],
            donts: [
                "Don’t keep adding to the full pipe"
            ],
            why: "The guide gives 2–3 months for compost to form."
        ),
        RecipeRecordStep(
            shortTitle: "Harvest",
            title: "Lift and harvest",
            duration: "20 min",
            action: .strain,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Lift the pipe and collect the compost",
                "Use the soil around it too"
            ],
            donts: [
                "Don’t use unfinished material"
            ],
            why: "Ready when dark brown, crumbly and earthy-smelling, with the original scraps no longer visible."
        )
    ],
    usage: [
        RecipeUsageLine(
            symbol: "leaf",
            text: "Spread on the surrounding bed or mix into pots (1 part to 2–3 parts soil)"
        )
    ],
    storage: "Covered, slightly moist.",
    shelfLife: "Several months (practical guidance).",
    safety: [
        "Keep covered.",
        "Do not use unfinished compost."
    ],
    warningSigns: [
        "Smell: add more browns.",
        "Waterlogging: move the pipe to drier soil."
    ],
    references: [
        RecipeReference(
            sourceID: "mohuaGuide",
            supports: """
                Pipe composting: 180 cm PVC, 15 or 25 cm diameter, 5 mm holes, 30 cm pit, 1:1 browns, fills in about 2 \
                weeks, compost in 2–3 months (pp. 23–29)
                """
        )
    ],
    art: .pile,
    artLabel: "Pipe"
)

private let acceleratorRecord = RecipeRecord(
    id: "accelerator",
    category: .compost,
    recipeType: "starter",
    typeLabel: "Compost starter",
    name: "Compost accelerator",
    teaser: "Cow dung, jaggery, bucket",
    gives: "Kick-starts composting",
    summary: "MoHUA’s dung–jaggery starter liquid, added in small amounts to speed up home compost.",
    difficulty: "Easy",
    prepTime: "5 hours",
    readyIn: "3 days",
    output: "About 10 litres",
    environment: "Outdoors in shade",
    evidence: .established,
    evidenceNote: "Quantities and use are from the MoHUA guidebook.",
    purpose: "Adds microbes to new or slow compost.",
    benefits: [
        "Helps compost start working"
    ],
    suitableFor: [
        "Home compost pots, drums and pits"
    ],
    notSuitableFor: [
        "Direct use on plants: it is for compost only"
    ],
    role: "Compost additive, not a fertiliser.",
    ingredients: [
        RecipeIngredient(name: "Fresh cow dung", quantity: "1–2 kg", alternative: nil),
        RecipeIngredient(name: "Jaggery", quantity: "1 kg", alternative: nil),
        RecipeIngredient(name: "Water", quantity: "About 10 litres", alternative: nil)
    ],
    equipment: [
        "20 litre bucket",
        "Stick",
        "Cloth cover",
        "Gloves"
    ],
    beforeYouStart: [
        "This is for compost, not for pouring on plants.",
        "Use gloves; make it outdoors."
    ],
    steps: [
        RecipeRecordStep(
            shortTitle: "Settle",
            title: "Settle the dung in water",
            duration: "4–5 hours",
            action: .rest,
            basis: .source,
            waitLabel: "Settling · 4–5 hours",
            dos: [
                "Mix 1–2 kg dung into water in a 20 litre bucket",
                "Let it settle 4–5 hours"
            ],
            donts: [
                "Don’t use dung from animals on medication if you can avoid it (precaution)"
            ],
            why: "Settling separates the liquid that carries the microbes."
        ),
        RecipeRecordStep(
            shortTitle: "Jaggery",
            title: "Add jaggery to make 10 litres",
            duration: "10 min",
            action: .mix,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Take the liquid and add 1 kg jaggery",
                "Top up to about 10 litres and stir"
            ],
            donts: [
                "Don’t seal the bucket"
            ],
            why: "Jaggery feeds the microbes."
        ),
        RecipeRecordStep(
            shortTitle: "Stir",
            title: "Stir daily for 3 days",
            duration: "3 days",
            action: .rest,
            basis: .source,
            waitLabel: "Activating · 3 days",
            dos: [
                "Stir once or twice a day",
                "Keep covered with cloth"
            ],
            donts: [
                "Don’t leave in sun"
            ],
            why: "The guide stirs the mix for 3 days before use."
        ),
        RecipeRecordStep(
            shortTitle: "Use",
            title: "Add to compost",
            duration: "1 min",
            action: .apply,
            basis: .source,
            waitLabel: nil,
            dos: [
                "Sprinkle 50–100 ml over each new addition of waste"
            ],
            donts: [
                "Don’t pour it on plants"
            ],
            why: "Small amounts are enough to bring in microbes."
        )
    ],
    usage: [
        RecipeUsageLine(symbol: "drop", text: "50–100 ml over each addition of waste to the composter")
    ],
    storage: "Covered bucket in shade.",
    shelfLife: "Not stated in the guidebook; make fresh batches as needed.",
    safety: [
        "Wear gloves; wash hands.",
        "For compost only."
    ],
    warningSigns: [
        "Maggots: keep covered."
    ],
    references: [
        RecipeReference(
            sourceID: "mohuaGuide",
            supports: """
                Accelerator: 1–2 kg dung settled 4–5 hours in a 20 L bucket, add 1 kg jaggery to make 10 L, stir for 3 \
                days, use 50–100 ml per addition (pp. 6–8)
                """
        )
    ],
    art: .wash,
    artLabel: "Starter"
)

extension RecipeLibrary {
    /// Compost, part 2, in Explore order.
    static let compostPart2: [RecipeRecord] = [
        pipeCompostRecord,
        acceleratorRecord
    ]
}
