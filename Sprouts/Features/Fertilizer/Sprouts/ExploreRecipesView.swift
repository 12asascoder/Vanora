import SwiftUI
import UIKit

struct ExploreRecipesView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var batchStore: BatchStore

    @State private var selectedRecipe = 0

    private let recipes: [FertilizerRecipe] = [
        FertilizerRecipe(
            id: "banana",
            title: "Banana Peel Fertilizer",
            detail: "A potassium-rich option made from banana peels.",
            symbol: "leaf.fill",
            ingredientIDs: ["banana"]
        ),
        FertilizerRecipe(
            id: "eggshell",
            title: "Eggshell Calcium Solution",
            detail: "A calcium-focused preparation for suitable plants and soil.",
            symbol: "circle.grid.2x2.fill",
            ingredientIDs: ["eggshell"]
        ),
        FertilizerRecipe(
            id: "tea",
            title: "Tea Leaf Compost",
            detail: "Reuse used tea leaves in your plant-care routine.",
            symbol: "cup.and.saucer.fill",
            ingredientIDs: ["tea"]
        ),
        FertilizerRecipe(
            id: "leaves",
            title: "Dry Leaf Compost",
            detail: "Give fallen dry leaves a useful second life.",
            symbol: "wind",
            ingredientIDs: ["leaves"]
        )
    ]

    private let lime = Color(
        red: 0.9255,
        green: 0.9529,
        blue: 0.6196
    )

    private let navy = Color(
        red: 0.10,
        green: 0.17,
        blue: 0.25
    )

    private let green = Color(
        red: 0.12,
        green: 0.45,
        blue: 0.25
    )

    private let mutedGreen = Color(
        red: 0.39,
        green: 0.47,
        blue: 0.39
    )

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                lime.ignoresSafeArea()

                VStack(spacing: 70) {
                    pageHeader
                        .padding(.horizontal, 20)
                        .padding(.top, 0)

                    recipeCarousel
                        .frame(
                            height: max(400, geometry.size.height - 235)
                        )

                    pageIndicator
                        .padding(.top, 2)
                        .padding(.bottom, 12)
                }
                .frame(maxHeight: .infinity, alignment: .top)
            }
        }
        .navigationBarBackButtonHidden()
        .toolbar(.hidden, for: .navigationBar)
        .toolbarVisibility(.hidden, for: .navigationBar)
        .toolbarVisibility(.hidden, for: .tabBar)
        .coversFertilizerTabBar()
        .preferredColorScheme(.light)
    }

    // MARK: - Page Header
    private var pageHeader: some View {
        HStack(spacing: 12) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(
                        SproutsFont.display(
                            size: 18,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(navy)
                    .frame(width: 44, height: 44)
                    .background(.white)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Go back")

            Text("Explore Recipes")
                .font(
                    SproutsFont.display(
                        size: 27,
                        weight: .bold
                    )
                )
                .tracking(-0.5)
                .foregroundStyle(navy)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Spacer(minLength: 0)
        }
    }

    // MARK: - Recipe Carousel
    private var recipeCarousel: some View {
        TabView(selection: $selectedRecipe) {
            ForEach(
                Array(recipes.enumerated()),
                id: \.element.id
            ) { index, recipe in
                RecipeFlashcard(
                    recipe: recipe,
                    navy: navy,
                    green: green,
                    mutedGreen: mutedGreen
                ) {
                    GuidedPreparationView(recipe: recipe)
                        .environmentObject(batchStore)
                }
                .tag(index)
                .padding(.horizontal, 20)
                .padding(.vertical, 30)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
    }

    // MARK: - Page Indicator
    private var pageIndicator: some View {
        HStack(spacing: 9) {
            ForEach(recipes.indices, id: \.self) { index in
                Capsule()
                    .fill(
                        selectedRecipe == index
                            ? green
                            : green.opacity(0.30)
                    )
                    .frame(
                        width: selectedRecipe == index ? 22 : 7,
                        height: 7
                    )
                    .animation(
                        .easeInOut(duration: 0.2),
                        value: selectedRecipe
                    )
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            "Recipe \(selectedRecipe + 1) of \(recipes.count)"
        )
    }
}

// MARK: - Recipe Flashcard

private struct RecipeFlashcard<Destination: View>: View {
    let recipe: FertilizerRecipe
    let navy: Color
    let green: Color
    let mutedGreen: Color
    let destination: () -> Destination

    var body: some View {
        VStack(spacing: 0) {
            recipeImage

            VStack(alignment: .leading, spacing: 14) {
                Text(recipeSubtitle)
                    .font(
                        SproutsFont.display(
                            size: 12,
                            weight: .medium
                        )
                    )
                    .foregroundStyle(green)

                Text(recipe.title)
                    .font(
                        SproutsFont.display(
                            size: 23,
                            weight: .bold
                        )
                    )
                    .tracking(-0.4)
                    .foregroundStyle(navy)
                    .fixedSize(horizontal: false, vertical: true)

                durationBadge

                Text("IDEAL FOR PLANTS LIKE")
                    .font(
                        SproutsFont.display(
                            size: 12,
                            weight: .bold
                        )
                    )
                    .foregroundStyle(navy)
                    .padding(.top, 4)

                tagRow(plants, plain: true)

                Spacer(minLength: 8)

                openRecipeButton
            }
            .padding(16)
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity,
                alignment: .topLeading
            )
        }
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 26))
        .overlay {
            RoundedRectangle(cornerRadius: 26)
                .stroke(green.opacity(0.12), lineWidth: 1)
        }
        .shadow(color: green.opacity(0.08), radius: 10, y: 4)
    }

    // MARK: - Recipe Image
    private var recipeImage: some View {
        GeometryReader { geometry in
            recipePhoto
                .resizable()
                .scaledToFill()
                .frame(
                    width: geometry.size.width,
                    height: geometry.size.height
                )
                .clipped()
                .accessibilityLabel("\(recipe.title) ingredients")
        }
        .frame(height: 170)
        .clipped()
    }

    private var recipePhoto: Image {
        if let photo = UIImage(named: imageName) {
            return Image(uiImage: photo)
        }
        return Image(systemName: "leaf.fill")
    }

    private var imageName: String {
        switch recipe.id {
        case "banana":
            return "fertilizer_banana_peel"
        case "eggshell":
            return "fertilizer_eggshell_calcium"
        case "tea":
            return "fertilizer_tea_leaves"
        case "leaves":
            return "fertilizer_dry_leaves"
        default:
            return "fertilizer_banana_peel"
        }
    }

    // MARK: - Recipe Subtitle
    private var recipeSubtitle: String {
        switch recipe.id {
        case "banana":
            return "HIGH IN POTASSIUM"
        case "eggshell":
            return "NATURAL CALCIUM SOURCE"
        case "tea":
            return "ORGANIC MATTER FOR SOIL"
        default:
            return "CARBON-RICH COMPOST"
        }
    }

    // MARK: - Duration

    private var duration: String {
        switch recipe.id {
        case "banana":
            return "24–48 hours"
        case "eggshell":
            return "7–14 days"
        case "tea":
            return "2–4 weeks"
        default:
            return "4–8 weeks"
        }
    }

    private var durationBadge: some View {
        Label(duration, systemImage: "clock")
            .font(
                SproutsFont.display(
                    size: 12,
                    weight: .medium
                )
            )
            .foregroundStyle(mutedGreen)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(
                Color(red: 0.96, green: 0.94, blue: 0.93)
            )
            .clipShape(Capsule())
    }

    // MARK: - Ideal Plants

    private var plants: [String] {
        switch recipe.id {
        case "banana":
            return ["Monstera", "Pothos", "Tomatoes"]
        case "eggshell":
            return ["Peace Lily", "Tomatoes"]
        case "tea":
            return ["Ferns", "Pothos"]
        default:
            return ["Outdoor Plants", "Flowering Plants"]
        }
    }
    private func tagRow(
        _ values: [String],
        plain: Bool = false
    ) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 6) {
                ForEach(values, id: \.self) { value in
                    tag(value, plain: plain)
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                ForEach(values, id: \.self) { value in
                    tag(value, plain: plain)
                }
            }
        }
    }
    private func tag(_ value: String, plain: Bool) -> some View {
        Text(value)
            .font(
                SproutsFont.display(
                    size: 12,
                    weight: .medium
                )
            )
            .foregroundStyle(plain ? green : navy)
            .padding(.horizontal, 9)
            .padding(.vertical, 7)
            .background(plain ? Color.clear : green.opacity(0.09))
            .clipShape(Capsule())
    }

    // MARK: - Start Making Button
    private var openRecipeButton: some View {
        NavigationLink(destination: destination) {
            Text("Start Making")
                .font(
                    SproutsFont.display(
                        size: 17,
                        weight: .semibold
                    )
                )
                .foregroundStyle(.white)
                .padding(.horizontal, 18)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(green)
                .clipShape(Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
// MARK: - Preview
#Preview {
    NavigationStack {
        ExploreRecipesView()
            .environmentObject(BatchStore())
    }
}
