import Foundation

enum MockFertilizerData {
    static func ingredients() -> [KitchenIngredient] {
        [
            KitchenIngredient(
                id: UUID(uuidString: "a1111111-1111-1111-1111-111111111111") ?? UUID(),
                name: "Banana Peels",
                unit: "Peels",
                quantity: 3,
                isSelected: true,
                isCustom: false
            ),
            KitchenIngredient(
                id: UUID(uuidString: "a2222222-2222-2222-2222-222222222222") ?? UUID(),
                name: "Used Tea Leaves",
                unit: "Cup",
                quantity: 1,
                isSelected: true,
                isCustom: false
            ),
            KitchenIngredient(
                id: UUID(uuidString: "a3333333-3333-3333-3333-333333333333") ?? UUID(),
                name: "Eggshells",
                unit: "Shells",
                quantity: 4,
                isSelected: true,
                isCustom: false
            ),
            KitchenIngredient(
                id: UUID(uuidString: "a4444444-4444-4444-4444-444444444444") ?? UUID(),
                name: "Dry Leaves",
                unit: "Handfuls",
                quantity: 0,
                isSelected: false,
                isCustom: false
            ),
            KitchenIngredient(
                id: UUID(uuidString: "a5555555-5555-5555-5555-555555555555") ?? UUID(),
                name: "Vegetable Scraps",
                unit: "Cups",
                quantity: 0,
                isSelected: false,
                isCustom: false
            ),
            KitchenIngredient(
                id: UUID(uuidString: "a6666666-6666-6666-6666-666666666666") ?? UUID(),
                name: "Finished Compost",
                unit: "Cups",
                quantity: 0,
                isSelected: false,
                isCustom: false
            )
        ]
    }

    static func recipes() -> [CatalogFertilizerRecipe] {
        [bananaRecipe, eggshellRecipe, dryLeafRecipe, teaLeafRecipe]
    }

    static func starterBatch() -> FertilizerBatch {
        FertilizerBatch(
            id: UUID(uuidString: "c1111111-1111-1111-1111-111111111111") ?? UUID(),
            name: "Banana Peel Fertilizer",
            recipeName: bananaRecipe.name,
            stage: .collecting,
            progress: 0,
            startedOn: Date(),
            notes: "",
            isComplete: false,
            currentStep: 0
        )
    }
}
