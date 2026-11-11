import Foundation

extension IngredientPickerData {
    static let recipes: [FertilizerRecipe] = FertilizerRecipe.catalog + [
        .init(
            id: "vegetable",
            title: "Vegetable Scrap Compost",
            detail: "Kitchen scraps for composting",
            symbol: "carrot.fill",
            ingredientIDs: ["vegetable"],
            category: .compost
        ),
        .init(
            id: "coffee",
            title: "Coffee Ground Compost",
            detail: "Coffee grounds for composting",
            symbol: "cup.and.saucer.fill",
            ingredientIDs: ["coffee"],
            category: .compost
        ),
        .init(
            id: "ricewater",
            title: "Rice Water",
            detail: "A water-based plant-care option",
            symbol: "drop.fill",
            ingredientIDs: ["ricewater"],
            category: .fertilisers
        ),
        .init(
            id: "fruit",
            title: "Fruit Scrap Compost",
            detail: "Fruit waste for composting",
            symbol: "leaf.fill",
            ingredientIDs: ["fruit"],
            category: .compost
        ),
        .init(
            id: "grass",
            title: "Grass Clipping Compost",
            detail: "Green material for composting",
            symbol: "leaf",
            ingredientIDs: ["grass"],
            category: .compost
        ),
        .init(
            id: "cocopeat",
            title: "Coco Peat Mix",
            detail: "Growing medium for suitable plants",
            symbol: "tree.fill",
            ingredientIDs: ["cocopeat"],
            category: .compost
        ),
        .init(
            id: "woodash",
            title: "Wood Ash Amendment",
            detail: "Use cautiously for suitable soils",
            symbol: "flame.fill",
            ingredientIDs: ["woodash"],
            category: .fertilisers
        )
    ]
}
