import Foundation

enum FertilizerCategory: String, CaseIterable, Identifiable {
    case all = "All"
    case fertilisers = "Fertilisers"
    case compost = "Compost"
    case vermicompost = "Vermicompost"

    var id: String { rawValue }
}

struct FertilizerPrepStep: Identifiable {
    let id: Int
    let title: String
    let dos: [String]
    let donts: [String]
    let waitHours: Int?
}

struct FertilizerRecipe: Identifiable {
    let id: String
    let title: String
    let detail: String
    let symbol: String
    let ingredientIDs: Set<String>
    let category: FertilizerCategory
    let durationLabel: String
    let difficulty: String
    let nutrient: String
    let beforeYouStart: [String]
    let youNeed: [String]
    let steps: [FertilizerPrepStep]
    let readyTip: String

    init(
        id: String,
        title: String,
        detail: String,
        symbol: String,
        ingredientIDs: Set<String>,
        category: FertilizerCategory = .fertilisers,
        durationLabel: String = "2–7 days",
        difficulty: String = "Easy",
        nutrient: String = "Organic",
        beforeYouStart: [String] = ["Prepare a clean jar and workspace."],
        youNeed: [String] = ["Kitchen scraps", "Water", "Jar"],
        steps: [FertilizerPrepStep] = FertilizerRecipe.defaultSteps,
        readyTip: String = "Use diluted on soil during the growing season."
    ) {
        self.id = id
        self.title = title
        self.detail = detail
        self.symbol = symbol
        self.ingredientIDs = ingredientIDs
        self.category = category
        self.durationLabel = durationLabel
        self.difficulty = difficulty
        self.nutrient = nutrient
        self.beforeYouStart = beforeYouStart
        self.youNeed = youNeed
        self.steps = steps
        self.readyTip = readyTip
    }

    private static let defaultSteps: [FertilizerPrepStep] = [
        FertilizerPrepStep(
            id: 0,
            title: "Collect materials",
            dos: ["Gather clean scraps"],
            donts: ["Don't use spoiled food"],
            waitHours: nil
        ),
        FertilizerPrepStep(
            id: 1,
            title: "Prepare the mix",
            dos: ["Combine in a clean container"],
            donts: ["Don't overfill"],
            waitHours: 24
        ),
        FertilizerPrepStep(
            id: 2,
            title: "Rest the batch",
            dos: ["Keep covered in shade"],
            donts: ["Don't leave in direct sun"],
            waitHours: 24
        ),
        FertilizerPrepStep(
            id: 3,
            title: "Strain or turn",
            dos: ["Finish the mix carefully"],
            donts: ["Don't rush unfinished batches"],
            waitHours: nil
        ),
        FertilizerPrepStep(
            id: 4,
            title: "Feed plants",
            dos: ["Apply diluted to soil"],
            donts: ["Don't soak leaves"],
            waitHours: nil
        )
    ]

    static let catalog: [FertilizerRecipe] = [
        FertilizerRecipe(
            id: "banana",
            title: "Banana peel tea",
            detail: "A potassium-rich option made from banana peels.",
            symbol: "leaf.fill",
            ingredientIDs: ["banana"],
            category: .fertilisers,
            durationLabel: "2 days",
            difficulty: "Easy",
            nutrient: "Potassium",
            beforeYouStart: [
                "Use peels from ripe bananas only.",
                "Keep the jar covered while steeping.",
                "Dilute before watering plants."
            ],
            youNeed: ["Banana peels", "Jar", "Water", "Strainer"],
            steps: [
                FertilizerPrepStep(
                    id: 0,
                    title: "Collect and chop the peels",
                    dos: ["Chop peels into small pieces", "Rinse lightly if dusty"],
                    donts: ["Don't use mouldy peels", "Don't add fruit flesh"],
                    waitHours: nil
                ),
                FertilizerPrepStep(
                    id: 1,
                    title: "Soak the peels",
                    dos: ["Cover peels with water", "Leave jar in shade"],
                    donts: ["Don't seal airtight", "Don't place in direct sun"],
                    waitHours: 24
                ),
                FertilizerPrepStep(
                    id: 2,
                    title: "Steep until rich",
                    dos: ["Stir once a day", "Keep liquid covered"],
                    donts: ["Don't let it smell rotten", "Don't skip dilution later"],
                    waitHours: 24
                ),
                FertilizerPrepStep(
                    id: 3,
                    title: "Strain the tea",
                    dos: ["Strain into a clean bottle", "Compost leftover peels"],
                    donts: ["Don't pour thick sludge on soil"],
                    waitHours: nil
                ),
                FertilizerPrepStep(
                    id: 4,
                    title: "Feed your plants",
                    dos: ["Dilute 1:5 with water", "Water soil, not leaves"],
                    donts: ["Don't use on seedlings undiluted"],
                    waitHours: nil
                )
            ],
            readyTip: "Dilute and water the soil every two weeks during growing season."
        ),
        FertilizerRecipe(
            id: "eggshell",
            title: "Eggshell calcium powder",
            detail: "A calcium-focused preparation for suitable plants and soil.",
            symbol: "circle.grid.2x2.fill",
            ingredientIDs: ["eggshell"],
            category: .fertilisers,
            durationLabel: "7–14 days",
            difficulty: "Easy",
            nutrient: "Calcium",
            beforeYouStart: [
                "Rinse shells thoroughly.",
                "Dry completely before grinding.",
                "Use sparingly in potting mix."
            ],
            youNeed: ["Eggshells", "Tray", "Grinder", "Jar"],
            steps: [
                FertilizerPrepStep(
                    id: 0,
                    title: "Collect and rinse shells",
                    dos: ["Rinse residue away", "Keep shells in a bowl"],
                    donts: ["Don't leave egg white on shells"],
                    waitHours: nil
                ),
                FertilizerPrepStep(
                    id: 1,
                    title: "Dry completely",
                    dos: ["Spread on a tray", "Air-dry until brittle"],
                    donts: ["Don't grind damp shells"],
                    waitHours: 48
                ),
                FertilizerPrepStep(
                    id: 2,
                    title: "Grind to powder",
                    dos: ["Crush finely", "Store in a dry jar"],
                    donts: ["Don't leave sharp shards"],
                    waitHours: nil
                ),
                FertilizerPrepStep(
                    id: 3,
                    title: "Mix into soil",
                    dos: ["Blend a spoon into compost", "Water lightly after"],
                    donts: ["Don't pile powder on stems"],
                    waitHours: nil
                ),
                FertilizerPrepStep(
                    id: 4,
                    title: "Feed and rest",
                    dos: ["Repeat monthly as needed"],
                    donts: ["Don't over-apply calcium"],
                    waitHours: nil
                )
            ],
            readyTip: "A light top-dress every month supports fruiting plants."
        ),
        FertilizerRecipe(
            id: "kitchen",
            title: "Kitchen compost",
            detail: "Turn everyday scraps into dark compost for pots and beds.",
            symbol: "trash.fill",
            ingredientIDs: ["leaves", "tea"],
            category: .compost,
            durationLabel: "4 weeks",
            difficulty: "Medium",
            nutrient: "Organic matter",
            beforeYouStart: [
                "Balance greens and browns.",
                "Keep the pile moist, not soggy.",
                "Turn once a week."
            ],
            youNeed: ["Kitchen scraps", "Dry leaves", "Bin", "Water"],
            steps: [
                FertilizerPrepStep(
                    id: 0,
                    title: "Layer greens and browns",
                    dos: ["Alternate scrap and leaf layers"],
                    donts: ["Don't add meat or dairy"],
                    waitHours: nil
                ),
                FertilizerPrepStep(
                    id: 1,
                    title: "Moisten the pile",
                    dos: ["Aim for wrung-sponge moisture"],
                    donts: ["Don't flood the bin"],
                    waitHours: 24
                ),
                FertilizerPrepStep(
                    id: 2,
                    title: "Let it heat",
                    dos: ["Keep lid closed", "Check warmth mid-week"],
                    donts: ["Don't ignore a sour smell"],
                    waitHours: 168
                ),
                FertilizerPrepStep(
                    id: 3,
                    title: "Turn the compost",
                    dos: ["Turn thoroughly once a week"],
                    donts: ["Don't leave wet clumps"],
                    waitHours: 168
                ),
                FertilizerPrepStep(
                    id: 4,
                    title: "Cure and use",
                    dos: ["Use when dark and crumbly"],
                    donts: ["Don't use unfinished compost on seedlings"],
                    waitHours: nil
                )
            ],
            readyTip: "Mix finished compost into potting soil at about 1:4."
        ),
        FertilizerRecipe(
            id: "worm",
            title: "Worm bin compost",
            detail: "Gentle vermicompost for houseplants and seedlings.",
            symbol: "tortoise.fill",
            ingredientIDs: ["tea", "leaves"],
            category: .vermicompost,
            durationLabel: "2 weeks",
            difficulty: "Medium",
            nutrient: "Castings",
            beforeYouStart: [
                "Keep bedding damp.",
                "Feed scraps weekly.",
                "Avoid citrus and onion in bulk."
            ],
            youNeed: ["Worm bin", "Bedding", "Scraps", "Spray bottle"],
            steps: [
                FertilizerPrepStep(
                    id: 0,
                    title: "Prep bedding",
                    dos: ["Moisten cardboard bedding"],
                    donts: ["Don't pack bedding too tight"],
                    waitHours: nil
                ),
                FertilizerPrepStep(
                    id: 1,
                    title: "Add worms and scraps",
                    dos: ["Bury scraps under bedding"],
                    donts: ["Don't overfeed on day one"],
                    waitHours: 24
                ),
                FertilizerPrepStep(
                    id: 2,
                    title: "Feed weekly",
                    dos: ["Add a small scrap pocket"],
                    donts: ["Don't leave food on the surface"],
                    waitHours: 168
                ),
                FertilizerPrepStep(
                    id: 3,
                    title: "Check moisture",
                    dos: ["Mist if bedding feels dry"],
                    donts: ["Don't let the bin flood"],
                    waitHours: 48
                ),
                FertilizerPrepStep(
                    id: 4,
                    title: "Harvest castings",
                    dos: ["Separate worms gently", "Use castings sparingly"],
                    donts: ["Don't bake castings in sun"],
                    waitHours: nil
                )
            ],
            readyTip: "Top-dress pots with a thin layer of castings once a month."
        )
    ]

    static func recipe(id: String) -> FertilizerRecipe? {
        catalog.first { $0.id == id }
    }
}
