import Foundation

protocol FertilizerServing: AnyObject {
    func ingredients() -> [KitchenIngredient]
    func recipes() -> [CatalogFertilizerRecipe]
    func recipes(matching ingredients: [KitchenIngredient]) -> [CatalogFertilizerRecipe]
    func starterBatches() -> [FertilizerBatch]
}

final class MockFertilizerService: FertilizerServing {
    func ingredients() -> [KitchenIngredient] {
        MockFertilizerData.ingredients()
    }

    func recipes() -> [CatalogFertilizerRecipe] {
        MockFertilizerData.recipes()
    }

    func recipes(matching ingredients: [KitchenIngredient]) -> [CatalogFertilizerRecipe] {
        let selected = Set(ingredients.filter(\.isSelected).map(\.name).map { $0.lowercased() })
        if selected.isEmpty {
            return recipes()
        }
        return recipes().filter { recipe in
            recipe.ingredients.contains { selected.contains($0.name.lowercased()) }
                || selected.contains(where: { name in
                    recipe.name.lowercased().contains(name.split(separator: " ").first.map(String.init) ?? name)
                })
        }
    }

    func starterBatches() -> [FertilizerBatch] {
        []
    }
}
