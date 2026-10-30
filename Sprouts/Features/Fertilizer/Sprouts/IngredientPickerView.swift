import SwiftUI

struct IngredientPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var batchStore: BatchStore
    @EnvironmentObject private var navigation: SproutsNavigation

    @State private var searchText = ""
    @State private var showRecipes = false
    @State private var showPersonalizedPreparation = false
    @State private var ingredients = IngredientPickerData.ingredients
    @State private var preparationBatchID: String?

    private let featuredIDs = IngredientPickerData.featuredIDs
    private let searchAliases = IngredientPickerData.searchAliases

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    private var selectedCount: Int {
        ingredients.filter(\.isSelected).count
    }

    private var selectedIngredientNames: [String] {
        ingredients.filter(\.isSelected).map(\.name)
    }

    private var selectedIngredients: [PickerIngredient] {
        ingredients.filter(\.isSelected)
    }

    private var filteredIngredients: [PickerIngredient] {
        let query = searchText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !query.isEmpty else {
            return ingredients.filter { featuredIDs.contains($0.id) }
        }

        return ingredients.filter { ingredient in
            matchesSearch(query: query, ingredient: ingredient)
        }
    }

    private func matchesSearch(
        query: String,
        ingredient: PickerIngredient
    ) -> Bool {
        let names = [ingredient.name, ingredient.id]
            + (searchAliases[ingredient.id] ?? [])

        return names.contains {
            $0.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        ZStack {
            Color.pickerBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        IngredientPickerHeader {
                            dismiss()
                        }

                        Text("What ingredients do you have?")
                            .font(
                                SproutsFont.display(
                                    size: 24,
                                    weight: .bold
                                )
                            )
                            .tracking(-0.5)
                            .foregroundStyle(Color.pickerText)
                            .fixedSize(
                                horizontal: false,
                                vertical: true
                            )
                            .padding(.top, 28)

                        IngredientSearchBar(searchText: $searchText)
                            .padding(.top, 12)

                        IngredientSelectionHeader(
                            selectedCount: selectedCount,
                            onClear: clearSelection
                        )
                        .padding(.top, 20)

                        ingredientGrid
                    }
                    .padding(.horizontal, 17)
                    .padding(.top, 16)
                    .padding(.bottom, 18)
                }

                bottomButton
            }
        }
        .preferredColorScheme(.light)
        .navigationBarBackButtonHidden()
        .toolbar(.hidden, for: .navigationBar)
        .toolbarVisibility(.hidden, for: .navigationBar)
        .toolbarVisibility(.hidden, for: .tabBar)
        .coversFertilizerTabBar()
        .sheet(isPresented: $showRecipes) {
            IngredientRecipesSheet(
                ingredients: selectedIngredients,
                onDone: handleRecipesDone
            )
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
        .navigationDestination(
            isPresented: $showPersonalizedPreparation
        ) {
            PersonalizedPreparationView(
                ingredients: selectedIngredientNames,
                existingBatchID: preparationBatchID
            )
            .environmentObject(batchStore)
            .navigationBarBackButtonHidden()
            .toolbar(.hidden, for: .navigationBar)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .toolbarVisibility(.hidden, for: .tabBar)
            .coversFertilizerTabBar()
        }
    }

    @ViewBuilder
    private var ingredientGrid: some View {
        if filteredIngredients.isEmpty {
            IngredientSearchEmptyState(searchText: $searchText)
                .padding(.top, 32)
        } else {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(filteredIngredients) { ingredient in
                    IngredientPickerCard(
                        ingredient: ingredient,
                        onToggleSelection: {
                            toggleSelection(ingredient.id)
                        }
                    )
                }
            }
            .padding(.top, 14)
        }
    }

    private func clearSelection() {
        for index in ingredients.indices {
            ingredients[index].isSelected = false
        }
    }

    private func toggleSelection(_ id: String) {
        guard let index = ingredients.firstIndex(
            where: { $0.id == id }
        ) else {
            return
        }

        ingredients[index].isSelected.toggle()
    }

    private func handleRecipesDone() {
        guard selectedCount > 0 else {
            showRecipes = false
            return
        }

        preparationBatchID = UUID().uuidString
        showRecipes = false

        DispatchQueue.main.async {
            showPersonalizedPreparation = true
        }
    }

    private var bottomButton: some View {
        Button {
            guard selectedCount > 0 else {
                return
            }

            showRecipes = true
        } label: {
            Text("View Selected Ingredients (\(selectedCount))")
                .font(
                    SproutsFont.display(
                        size: 16,
                        weight: .semibold
                    )
                )
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 60)
                .background(Color.pickerGreen)
                .clipShape(Capsule())
                .shadow(
                    color: Color.pickerGreen.opacity(0.16),
                    radius: 12,
                    x: 0,
                    y: 5
                )
        }
        .buttonStyle(.plain)
        .disabled(selectedCount == 0)
        .opacity(selectedCount == 0 ? 0.75 : 1)
        .padding(.horizontal, 33)
        .padding(.top, 10)
        .padding(.bottom, 22)
        .background(Color.pickerBackground)
    }
}
