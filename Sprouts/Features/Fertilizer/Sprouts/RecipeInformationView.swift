import SwiftUI

struct RecipeInformationView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var batchStore: BatchStore
    let recipe: FertilizerRecipe

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        SproutBackButton { dismiss() }
                        Spacer()
                    }

                    ZStack {
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(PlantPotChrome.sage.opacity(0.35))
                            .frame(height: 180)
                        Image(systemName: recipe.symbol)
                            .font(.system(size: 48, weight: .semibold))
                            .foregroundColor(PlantPotChrome.forest)
                    }

                    Text(recipe.title)
                        .font(PlantPotChrome.title(28))
                        .foregroundColor(PlantPotChrome.ink)

                    Text(recipe.detail)
                        .font(PlantPotChrome.body(15))
                        .foregroundColor(PlantPotChrome.muted)

                    sectionTitle("Before you start")
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(recipe.beforeYouStart, id: \.self) { tip in
                            HStack(alignment: .top, spacing: 8) {
                                Circle()
                                    .fill(PlantPotChrome.forest)
                                    .frame(width: 6, height: 6)
                                    .padding(.top, 6)
                                Text(tip)
                                    .font(PlantPotChrome.body(14))
                                    .foregroundColor(PlantPotChrome.ink)
                            }
                        }
                    }

                    sectionTitle("You’ll need")
                    LazyVGrid(
                        columns: [GridItem(.adaptive(minimum: 110), spacing: 8)],
                        alignment: .leading,
                        spacing: 8
                    ) {
                        ForEach(recipe.youNeed, id: \.self) { item in
                            Text(item)
                                .font(PlantPotChrome.caption(12))
                                .foregroundColor(PlantPotChrome.ink)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .frame(maxWidth: .infinity)
                                .background(
                                    Capsule().fill(PlantPotChrome.sage.opacity(0.35))
                                )
                        }
                    }
                }
                .padding(20)
                .padding(.bottom, 100)
            }

            NavigationLink {
                GuidedPreparationView(recipe: recipe)
                    .environmentObject(batchStore)
            } label: {
                Text("Start making")
                    .font(PlantPotChrome.heading(16))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Capsule().fill(PlantPotChrome.forest))
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
            .background(PlantPotChrome.cream.ignoresSafeArea(edges: .bottom))
        }
        .background(PlantPotChrome.cream.ignoresSafeArea())
        .navigationBarBackButtonHidden()
        .toolbar(.hidden, for: .navigationBar)
        .coversFertilizerTabBar()
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(PlantPotChrome.heading(18))
            .foregroundColor(PlantPotChrome.ink)
    }
}

#Preview {
    NavigationStack {
        RecipeInformationView(recipe: FertilizerRecipe.catalog[0])
            .environmentObject(BatchStore())
    }
}
