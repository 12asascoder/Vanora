import SwiftUI

struct ExploreRecipesView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var batchStore: BatchStore
    @State private var category: FertilizerCategory = .all

    private var recipes: [FertilizerRecipe] {
        let all = FertilizerRecipe.catalog
        if category == .all { return all }
        return all.filter { $0.category == category }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                SproutBackButton { dismiss() }
                Text("Explore recipes")
                    .font(PlantPotChrome.title(24))
                    .foregroundColor(PlantPotChrome.ink)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(FertilizerCategory.allCases) { item in
                        filterChip(item)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
            }

            ScrollView {
                LazyVStack(spacing: 14) {
                    ForEach(recipes) { recipe in
                        NavigationLink {
                            RecipeInformationView(recipe: recipe)
                                .environmentObject(batchStore)
                        } label: {
                            recipeCard(recipe)
                        }
                        .buttonStyle(.plain)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 28)
                .animation(.easeInOut(duration: 0.25), value: category)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(PlantPotChrome.cream.ignoresSafeArea())
        .navigationBarBackButtonHidden()
        .toolbar(.hidden, for: .navigationBar)
        .coversFertilizerTabBar()
    }

    private func filterChip(_ item: FertilizerCategory) -> some View {
        let selected = category == item
        return Button {
            withAnimation(.easeInOut(duration: 0.25)) {
                category = item
            }
        } label: {
            Text(item.rawValue)
                .font(PlantPotChrome.caption(12))
                .foregroundColor(selected ? .white : PlantPotChrome.ink)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Capsule().fill(selected ? PlantPotChrome.forest : PlantPotChrome.card))
                .overlay(
                    Capsule().stroke(PlantPotChrome.forest.opacity(selected ? 0 : 0.15), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }

    private func recipeCard(_ recipe: FertilizerRecipe) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(PlantPotChrome.sage.opacity(0.35))
                        .frame(width: 64, height: 64)
                    Image(systemName: recipe.symbol)
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(PlantPotChrome.forest)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(recipe.title)
                        .font(PlantPotChrome.heading(17))
                        .foregroundColor(PlantPotChrome.ink)
                    Text("\(recipe.durationLabel) · \(recipe.difficulty)")
                        .font(PlantPotChrome.caption(12))
                        .foregroundColor(PlantPotChrome.muted)
                }
                Spacer(minLength: 0)
            }
            Text(recipe.nutrient.uppercased())
                .font(PlantPotChrome.caption(11))
                .foregroundColor(PlantPotChrome.forest)
                .tracking(0.6)
            Text("View recipe")
                .font(PlantPotChrome.heading(15))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Capsule().fill(PlantPotChrome.forest))
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(PlantPotChrome.card.opacity(0.96))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
        )
    }
}

#Preview {
    NavigationStack {
        ExploreRecipesView()
            .environmentObject(BatchStore())
    }
}
