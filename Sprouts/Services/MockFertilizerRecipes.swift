import Foundation

extension MockFertilizerData {
    static let bananaRecipe = CatalogFertilizerRecipe(
        id: UUID(uuidString: "b1111111-1111-1111-1111-111111111111") ?? UUID(),
        name: "Banana Peel Fertilizer",
        summary: "Turn leftover peels into a potassium-rich soak for leafy plants.",
        imageName: "BananaPeel",
        highlights: ["HIGH IN POTASSIUM"],
        idealFor: ["Monstera", "Pothos", "Tomatoes"],
        duration: "24–48 hours",
        category: "Kitchen scraps",
        ingredients: [
            RecipeIngredient(id: UUID(), name: "Banana peels", amount: "3 peels"),
            RecipeIngredient(id: UUID(), name: "Water", amount: "1 litre")
        ],
        steps: [
            step(StepSeed(
                number: 1,
                title: "Chop the Peels",
                symbol: "leaf.fill",
                needs: ["Banana peels", "Clean knife"],
                detail: "Cut banana peels into small strips so they break down faster."
            )),
            step(StepSeed(
                number: 2,
                title: "Soak Overnight",
                symbol: "drop.fill",
                needs: ["Chopped peels", "Jar of water"],
                detail: "Cover with water in a jar and rest for 24 hours out of direct sun."
            )),
            step(StepSeed(
                number: 3,
                title: "Strain the Tea",
                symbol: "cup.and.saucer.fill",
                needs: ["Soaked peels", "Strainer"],
                detail: "Strain the tea and keep the liquid for feeding."
            )),
            step(StepSeed(
                number: 4,
                title: "Dilute & Feed",
                symbol: "leaf.fill",
                needs: ["Banana tea", "Clean water"],
                detail: "Dilute 1:5 with water and feed plants once a week."
            ))
        ]
    )

    static let eggshellRecipe = CatalogFertilizerRecipe(
        id: UUID(uuidString: "b2222222-2222-2222-2222-222222222222") ?? UUID(),
        name: "Eggshell Calcium Solution",
        summary: "A slow-release calcium feed from rinsed, dried, and crushed shells.",
        imageName: "Eggshell",
        highlights: ["NATURAL CALCIUM SOURCE"],
        idealFor: ["Peace Lily", "Tomatoes"],
        duration: "7–14 days",
        category: "Kitchen scraps",
        ingredients: [
            RecipeIngredient(id: UUID(), name: "Clean eggshells", amount: "4–6 shells"),
            RecipeIngredient(id: UUID(), name: "Water", amount: "2 cups")
        ],
        steps: [
            step(StepSeed(
                number: 1,
                title: "Rinse & Cleanse Shells",
                symbol: "drop.fill",
                needs: ["Eggshells", "Clean water", "Small bowl"],
                detail: "Rinse eggshells with clean water to remove leftover residue."
            )),
            step(StepSeed(
                number: 2,
                title: "Dry Completely",
                symbol: "sun.max.fill",
                needs: ["Eggshells", "Parchment or cloth"],
                detail: "Allow shells to air-dry fully so they crush into a fine powder."
            )),
            step(StepSeed(
                number: 3,
                title: "Pulverize into Powder",
                symbol: "circle.grid.3x3.fill",
                needs: ["Dried shells", "Mortar or grinder"],
                detail: "Grind dry shells into a fine powder. Handle sharp fragments carefully.",
                tip: "Take your time with each step."
            )),
            step(StepSeed(
                number: 4,
                title: "Infuse or Top-Dress",
                symbol: "leaf.fill",
                needs: ["Eggshell powder", "Compost or soil"],
                detail: "Mix a small amount of powder into compost or soil. Eggshells release calcium slowly."
            ))
        ]
    )

    static let dryLeafRecipe = CatalogFertilizerRecipe(
        id: UUID(uuidString: "b3333333-3333-3333-3333-333333333333") ?? UUID(),
        name: "Dry Leaf Compost",
        summary: "Carbon-rich compost from fallen leaves for outdoor beds and blooms.",
        imageName: "DryLeaf",
        highlights: ["CARBON-RICH COMPOST"],
        idealFor: ["Outdoor Plants", "Flowering Plants"],
        duration: "4–8 weeks",
        category: "Garden waste",
        ingredients: [
            RecipeIngredient(id: UUID(), name: "Dry leaves", amount: "1 crate"),
            RecipeIngredient(id: UUID(), name: "Kitchen scraps", amount: "2 handfuls")
        ],
        steps: [
            step(StepSeed(
                number: 1,
                title: "Collect Dry Leaves",
                symbol: "leaf.fill",
                needs: ["Dry leaves", "Garden bag"],
                detail: "Gather fallen leaves that are dry and free of disease."
            )),
            step(StepSeed(
                number: 2,
                title: "Shred the Leaves",
                symbol: "scissors",
                needs: ["Dry leaves", "Hands or shears"],
                detail: "Crumble or shred leaves so they break down faster."
            )),
            step(StepSeed(
                number: 3,
                title: "Layer the Pile",
                symbol: "square.grid.3x3.fill",
                needs: ["Shredded leaves", "Greens or scraps"],
                detail: "Alternate dry leaves with kitchen scraps for a balanced compost."
            )),
            step(StepSeed(
                number: 4,
                title: "Rest & Use",
                symbol: "clock.fill",
                needs: ["Leaf compost", "Garden bed"],
                detail: "Leave for 4–8 weeks, then mix into soil around outdoor plants."
            ))
        ]
    )

    static let teaLeafRecipe = CatalogFertilizerRecipe(
        id: UUID(uuidString: "b4444444-4444-4444-4444-444444444444") ?? UUID(),
        name: "Tea Leaf Compost",
        summary: "Reuse used tea leaves in your plant-care routine.",
        imageName: "TeaLeaf",
        highlights: ["ORGANIC MATTER FOR SOIL"],
        idealFor: ["Ferns", "Pothos"],
        duration: "2–4 weeks",
        category: "Kitchen scraps",
        ingredients: [
            RecipeIngredient(id: UUID(), name: "Used tea leaves", amount: "1 cup"),
            RecipeIngredient(id: UUID(), name: "Potting soil", amount: "2 cups")
        ],
        steps: [
            step(StepSeed(
                number: 1,
                title: "Dry Used Leaves",
                symbol: "sun.max.fill",
                needs: ["Used tea leaves", "Tray"],
                detail: "Spread used tea leaves and let them dry so they do not clump."
            )),
            step(StepSeed(
                number: 2,
                title: "Crumble the Leaves",
                symbol: "hand.raised.fill",
                needs: ["Dried tea leaves", "Bowl"],
                detail: "Crumble the dry leaves into a loose, soil-like texture."
            )),
            step(StepSeed(
                number: 3,
                title: "Mix with Soil",
                symbol: "leaf.fill",
                needs: ["Tea leaf crumbs", "Potting soil"],
                detail: "Blend a handful of tea leaves into potting mix for extra organic matter."
            )),
            step(StepSeed(
                number: 4,
                title: "Top-Dress Plants",
                symbol: "drop.fill",
                needs: ["Tea mix", "Ferns or pothos"],
                detail: "Sprinkle around the soil surface and water in gently."
            ))
        ]
    )

    static let blendRecipe = CatalogFertilizerRecipe(
        id: UUID(uuidString: "b5555555-5555-5555-5555-555555555555") ?? UUID(),
        name: "Kitchen Blend",
        summary: "A personalised fertiliser from the scraps you already have.",
        imageName: "BananaPeel",
        highlights: ["MADE FROM YOUR SCRAPS"],
        idealFor: ["Your garden"],
        duration: "24–48 hours",
        category: "Kitchen scraps",
        ingredients: [],
        steps: [
            step(StepSeed(
                number: 1,
                title: "Sort Your Ingredients",
                symbol: "leaf.fill",
                needs: ["Selected scraps"],
                detail: "Separate your selected kitchen scraps. Remove plastic, labels, and contaminated material."
            )),
            step(StepSeed(
                number: 2,
                title: "Rinse & Chop",
                symbol: "drop.fill",
                needs: ["Selected scraps", "Clean water"],
                detail: "Rinse scraps and chop them into small pieces so they break down evenly."
            )),
            step(StepSeed(
                number: 3,
                title: "Combine in a Jar",
                symbol: "cylinder.fill",
                needs: ["Chopped scraps", "Clean jar"],
                detail: "Add the chopped scraps to a jar or bucket, leaving room at the top."
            )),
            step(StepSeed(
                number: 4,
                title: "Steep the Blend",
                symbol: "clock.fill",
                needs: ["Filled jar", "Water"],
                detail: "Cover with water and rest in a shaded spot, stirring once a day."
            )),
            step(StepSeed(
                number: 5,
                title: "Strain & Store",
                symbol: "checkmark.seal.fill",
                needs: ["Steeped blend", "Bottle"],
                detail: "Strain the liquid, dilute before feeding, and compost the leftover pulp."
            ))
        ]
    )

    fileprivate static func step(_ item: StepSeed) -> RecipeStep {
        RecipeStep(
            id: UUID(),
            number: item.number,
            title: item.title,
            detail: item.detail,
            symbol: item.symbol,
            needs: item.needs,
            tip: item.tip
        )
    }
}

private struct StepSeed {
    var number: Int
    var title: String
    var symbol: String
    var needs: [String]
    var detail: String
    var tip: String?
}
