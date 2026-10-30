import SwiftUI

struct RecipeInformationView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var batchStore: BatchStore

    let recipe: FertilizerRecipe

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

    private let paleGreen = Color(
        red: 0.90,
        green: 0.95,
        blue: 0.85
    )

    var body: some View {
        ZStack {
            lime.ignoresSafeArea()

            VStack(spacing: 0) {
                header

                Spacer(minLength: 24)

                recipeContent

                Spacer(minLength: 24)

                startMakingButton
            }
            .padding(20)
        }
        .navigationBarBackButtonHidden()
        .toolbar(.hidden, for: .navigationBar)
        .toolbarVisibility(.hidden, for: .navigationBar)
        .toolbarVisibility(.hidden, for: .tabBar)
        .coversFertilizerTabBar()
        .preferredColorScheme(.light)
    }

    // MARK: - Header

    private var header: some View {
        HStack {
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

            Spacer()

            Text("RECIPE DETAILS")
                .font(
                    SproutsFont.display(
                        size: 12,
                        weight: .bold
                    )
                )
                .tracking(1.4)
                .foregroundStyle(green)

            Spacer()

            Image(systemName: "leaf.fill")
                .font(
                    SproutsFont.display(
                        size: 18,
                        weight: .semibold
                    )
                )
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(green)
                .clipShape(Circle())
        }
    }

    // MARK: - Recipe Content

    private var recipeContent: some View {
        VStack(spacing: 20) {
            Image(systemName: recipe.symbol)
                .font(
                    SproutsFont.display(
                        size: 42,
                        weight: .medium
                    )
                )
                .foregroundStyle(green)
                .frame(width: 88, height: 88)
                .background(paleGreen)
                .clipShape(
                    RoundedRectangle(cornerRadius: 26)
                )

            Text(recipe.title)
                .font(
                    SproutsFont.display(
                        size: 28,
                        weight: .bold
                    )
                )
                .foregroundStyle(navy)
                .multilineTextAlignment(.center)

            Text(recipe.detail)
                .font(
                    SproutsFont.display(size: 17)
                )
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            VStack(alignment: .leading, spacing: 10) {
                Label(
                    "Ingredients",
                    systemImage: "leaf"
                )
                .font(
                    SproutsFont.display(
                        size: 17,
                        weight: .semibold
                    )
                )
                .foregroundStyle(navy)

                Text(ingredientNames)
                    .font(
                        SproutsFont.display(size: 15)
                    )
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)
            .background(.white)
            .clipShape(
                RoundedRectangle(cornerRadius: 20)
            )
        }
        .padding(22)
        .frame(maxWidth: .infinity)
        .background(.white)
        .clipShape(
            RoundedRectangle(cornerRadius: 28)
        )
    }

    // MARK: - Ingredients

    private var ingredientNames: String {
        recipe.ingredientIDs
            .map(ingredientName)
            .joined(separator: ", ")
    }

    private func ingredientName(_ id: String) -> String {
        switch id {
        case "banana":
            return "Banana peels"
        case "eggshell":
            return "Eggshells"
        case "tea":
            return "Used tea leaves"
        case "leaves":
            return "Dry leaves"
        default:
            return id.capitalized
        }
    }

    // MARK: - Start Making Button

    private var startMakingButton: some View {
        NavigationLink {
            GuidedPreparationView(recipe: recipe)
                .environmentObject(batchStore)
        } label: {
            HStack {
                Text("Start Making")

                Spacer()

                Image(systemName: "arrow.right")
            }
            .font(
                SproutsFont.display(
                    size: 17,
                    weight: .semibold
                )
            )
            .foregroundStyle(.white)
            .padding(18)
            .background(green)
            .clipShape(
                RoundedRectangle(cornerRadius: 16)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        RecipeInformationView(
            recipe: FertilizerRecipe(
                id: "eggshell",
                title: "Eggshell Calcium Solution",
                detail: "Prepare eggshells for suitable plants.",
                symbol: "circle.grid.2x2.fill",
                ingredientIDs: ["eggshell"]
            )
        )
        .environmentObject(BatchStore())
    }
}
