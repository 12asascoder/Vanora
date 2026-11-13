import SwiftUI

// MARK: - Explore

/// Swipe through every tested recipe, filtered by kind.
struct FertiliserExploreView: View {
    let store: FertiliserStore
    @Binding var path: [FertiliserRoute]

    @State private var category: RecipeCategory?
    @State private var visibleID: FertiliserRecipe.ID?

    private var recipes: [FertiliserRecipe] { store.recipes(in: category) }

    var body: some View {
        VStack(spacing: 0) {
            FertiliserTopBar(onBack: goBack) {
                Text("Explore recipes")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(GardenPalette.ink)
            } trailing: {
                Color.clear.frame(width: 44, height: 44)
            }
            filterRow
                .padding(.top, 12)
            deck
                .padding(.top, 18)
            pageIndicator
                .padding(.top, 14)
            Spacer(minLength: 0)
        }
        .background(GardenPalette.canvas.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            visibleID = visibleID ?? recipes.first?.id
        }
    }

    private func goBack() {
        path.removeLast()
    }

    // MARK: - Filters

    private var filterRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                filterChip(title: "All", count: store.recipes.count, value: nil)
                ForEach(RecipeCategory.allCases) { kind in
                    filterChip(title: kind.title, count: store.recipes(in: kind).count, value: kind)
                }
            }
            .padding(.horizontal, 20)
        }
    }

    private func filterChip(title: String, count: Int, value: RecipeCategory?) -> some View {
        let isOn = category == value
        return Button {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                category = value
                visibleID = store.recipes(in: value).first?.id
            }
        } label: {
            HStack(spacing: 4) {
                Text(title)
                Text("\(count)")
                    .opacity(0.7)
            }
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(isOn ? GardenPalette.surface : GardenPalette.ink)
            .padding(.horizontal, 14)
            .frame(height: 36)
            .background(Capsule().fill(isOn ? GardenPalette.forest : GardenPalette.surface))
            .overlay(Capsule().stroke(isOn ? GardenPalette.forest : GardenPalette.borderStrong, lineWidth: 1))
        }
        .buttonStyle(GardenPressStyle())
        .accessibilityLabel("\(title), \(count) recipes")
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    // MARK: - Deck

    private var deck: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 14) {
                ForEach(recipes) { recipe in
                    FertiliserDeckCard(recipe: recipe) {
                        path.append(.recipe(recipe.id))
                    }
                    .scrollTransition(.interactive, axis: .horizontal) { content, phase in
                        content
                            .scaleEffect(phase.isIdentity ? 1 : 0.94)
                            .opacity(phase.isIdentity ? 1 : 0.75)
                    }
                }
            }
            .scrollTargetLayout()
            .padding(.vertical, 6)
        }
        .contentMargins(.horizontal, 45, for: .scrollContent)
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition(id: $visibleID)
        .frame(height: 490)
    }

    /// At most 11 dots around the visible card, so a long list still fits on screen.
    private var indicatorRecipes: ArraySlice<FertiliserRecipe> {
        let limit = 11
        guard recipes.count > limit else {
            return recipes[...]
        }
        let visible = recipes.firstIndex { $0.id == visibleID } ?? 0
        let start = min(max(0, visible - limit / 2), recipes.count - limit)
        return recipes[start..<(start + limit)]
    }

    private var pageIndicator: some View {
        VStack(spacing: 10) {
            HStack(spacing: 6) {
                ForEach(indicatorRecipes) { recipe in
                    Capsule()
                        .fill(recipe.id == visibleID ? GardenPalette.forest : GardenPalette.wood.opacity(0.35))
                        .frame(width: recipe.id == visibleID ? 22 : 8, height: 8)
                }
            }
            .animation(.spring(response: 0.35, dampingFraction: 0.8), value: visibleID)
            Text("Swipe to explore")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(GardenPalette.inkTertiary)
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Deck card

/// Large recipe card: art, kind, name, three quick facts and a button.
struct FertiliserDeckCard: View {
    let recipe: FertiliserRecipe
    let onOpen: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack {
                RecipeBackdrop(tint: recipe.tint)
                RecipeArtView(art: recipe.art)
            }
            .frame(height: 250)
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(recipe.typeLabel)
                        .gardenEyebrow()
                    Text(recipe.name)
                        .font(GardenFont.rounded(22))
                        .foregroundStyle(GardenPalette.ink)
                        .lineLimit(2)
                        .minimumScaleFactor(0.85)
                }
                HStack(alignment: .top, spacing: 20) {
                    fact(label: "Ready in", value: recipe.readyIn)
                    fact(label: "Effort", value: recipe.effort)
                    fact(label: "Gives", value: recipe.gives)
                }
                Spacer(minLength: 0)
                Button("View recipe", action: onOpen)
                    .buttonStyle(GardenCardButtonStyle(isProminent: true, height: 52))
            }
            .padding(.horizontal, 22)
            .padding(.top, 20)
            .padding(.bottom, 22)
        }
        .frame(width: 300, height: 476)
        .background(GardenPalette.surface)
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 30, style: .continuous).stroke(GardenPalette.border, lineWidth: 1))
        .shadow(color: Color(gardenHex: 0x3C2814).opacity(0.18), radius: 17, y: 18)
    }

    private func fact(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(GardenPalette.inkTertiary)
            Text(value)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(GardenPalette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - Previews

#Preview("Explore") {
    @Previewable @State var path: [FertiliserRoute] = [.explore]
    NavigationStack {
        FertiliserExploreView(store: FertiliserStore(), path: $path)
    }
}

#Preview("Deck card") {
    FertiliserDeckCard(recipe: PreviewFixtures.recipe, onOpen: {})
        .padding()
}
