import SwiftUI

struct IngredientRecipesSheet: View {
    let ingredients: [PickerIngredient]
    let onDone: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if ingredients.isEmpty {
                    emptyState
                } else {
                    ingredientList
                }
            }
            .background(Color.pickerBackground)
            .navigationTitle("Selected Ingredients")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                        onDone()
                    }
                    .font(
                        SproutsFont.display(
                            size: 17,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(Color.pickerGreen)
                }
            }
        }
    }

    // MARK: - Ingredient List

    private var ingredientList: some View {
        List {
            Section {
                ForEach(ingredients) { ingredient in
                    ingredientRow(ingredient)
                        .listRowBackground(Color.white)
                }
            } header: {
                Text("Your chosen ingredients")
                    .font(
                        SproutsFont.display(
                            size: 13,
                            weight: .medium
                        )
                    )
            } footer: {
                Text(
                    "These ingredients will be used to personalize your fertilizer preparation."
                )
                .font(
                    SproutsFont.display(size: 12)
                )
            }
        }
        .scrollContentBackground(.hidden)
    }

    // MARK: - Ingredient Row

    private func ingredientRow(
        _ ingredient: PickerIngredient
    ) -> some View {
        HStack(spacing: 14) {
            Image(systemName: ingredient.symbol)
                .font(
                    SproutsFont.display(
                        size: 22,
                        weight: .medium
                    )
                )
                .foregroundStyle(Color.pickerGreen)
                .frame(width: 48, height: 48)
                .background(Color.pickerGreen.opacity(0.10))
                .clipShape(RoundedRectangle(cornerRadius: 14))

            VStack(alignment: .leading, spacing: 5) {
                Text(ingredient.name)
                    .font(
                        SproutsFont.display(
                            size: 16,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(Color.pickerText)

                Text(ingredient.unit.capitalized)
                    .font(
                        SproutsFont.display(size: 13)
                    )
                    .foregroundStyle(Color.pickerOlive)
            }

            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .font(
                    SproutsFont.display(size: 21)
                )
                .foregroundStyle(Color.pickerGreen)
        }
        .padding(.vertical, 6)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "leaf.circle")
                .font(
                    SproutsFont.display(size: 48)
                )
                .foregroundStyle(Color.pickerGreen)

            Text("No ingredients selected")
                .font(
                    SproutsFont.display(
                        size: 20,
                        weight: .bold
                    )
                )
                .foregroundStyle(Color.pickerText)

            Text("Go back and select the ingredients you have.")
                .font(
                    SproutsFont.display(size: 14)
                )
                .foregroundStyle(Color.pickerOlive)
                .multilineTextAlignment(.center)
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
