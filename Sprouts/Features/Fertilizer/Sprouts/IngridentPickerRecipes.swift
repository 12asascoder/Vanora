//
//  IngridentPickerRecipes.swift
//  Sprouts
//
//  Created by user@17 on 26/10/26.
//
import Foundation

extension IngredientPickerData {
    static let recipes: [FertilizerRecipe] = [
        .init(
            id: "banana",
            title: "Banana Peel Brew",
            detail: "Potassium-focused organic brew",
            symbol: "leaf.fill",
            ingredientIDs: ["banana"]
        ),
        .init(
            id: "tea",
            title: "Tea Leaf Compost",
            detail: "Organic matter for composting",
            symbol: "cup.and.saucer.fill",
            ingredientIDs: ["tea"]
        ),
        .init(
            id: "eggshells",
            title: "Eggshell Amendment",
            detail: "Calcium source for suitable plants",
            symbol: "oval",
            ingredientIDs: ["eggshells"]
        ),
        .init(
            id: "dry",
            title: "Dry Leaf Compost",
            detail: "Carbon-rich compost material",
            symbol: "leaf.fill",
            ingredientIDs: ["dry"]
        ),
        .init(
            id: "vegetable",
            title: "Vegetable Scrap Compost",
            detail: "Kitchen scraps for composting",
            symbol: "carrot.fill",
            ingredientIDs: ["vegetable"]
        ),
        .init(
            id: "coffee",
            title: "Coffee Ground Compost",
            detail: "Coffee grounds for composting",
            symbol: "cup.and.saucer.fill",
            ingredientIDs: ["coffee"]
        ),
        .init(
            id: "ricewater",
            title: "Rice Water",
            detail: "A water-based plant-care option",
            symbol: "drop.fill",
            ingredientIDs: ["ricewater"]
        ),
        .init(
            id: "fruit",
            title: "Fruit Scrap Compost",
            detail: "Fruit waste for composting",
            symbol: "leaf.fill",
            ingredientIDs: ["fruit"]
        ),
        .init(
            id: "grass",
            title: "Grass Clipping Compost",
            detail: "Green material for composting",
            symbol: "leaf",
            ingredientIDs: ["grass"]
        ),
        .init(
            id: "cocopeat",
            title: "Coco Peat Mix",
            detail: "Growing medium for suitable plants",
            symbol: "tree.fill",
            ingredientIDs: ["cocopeat"]
        ),
        .init(
            id: "woodash",
            title: "Wood Ash Amendment",
            detail: "Use cautiously for suitable soils",
            symbol: "flame.fill",
            ingredientIDs: ["woodash"]
        )
    ]
}
