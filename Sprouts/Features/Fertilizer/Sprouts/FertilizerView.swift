import SwiftUI

struct FertilizerView: View {
    @EnvironmentObject private var batchStore: BatchStore
    @EnvironmentObject private var gardenStore: GardenStore

    var body: some View {
        ZStack {
            GardenStageBackground(
                store: gardenStore,
                moment: .station,
                allowsInteraction: false,
                isAnimated: false,
                washOpacity: 0.58
            )

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    activeBatchesSection
                    exploreSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 24)
            }
        }
        .environment(\.gardenAnimates, false)
        .environment(\.gardenAmbientPaused, true)
        .preferredColorScheme(.light)
        .navigationBarBackButtonHidden()
        .toolbar(.hidden, for: .navigationBar)
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Fertiliser")
                    .font(PlantPotChrome.title(28))
                    .foregroundColor(PlantPotChrome.ink)
                Text("Kitchen scraps into plant food.")
                    .font(PlantPotChrome.body(14))
                    .foregroundColor(PlantPotChrome.muted)
            }
            Spacer()
            if batchStore.batches.isEmpty == false {
                Text("\(batchStore.batches.count) batches")
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(PlantPotChrome.ink)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(PlantPotChrome.card.opacity(0.96)))
                    .overlay(Capsule().stroke(PlantPotChrome.forest.opacity(0.12), lineWidth: 1))
            }
        }
    }

    private var exploreSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Explore recipes")
                .font(PlantPotChrome.heading(18))
                .foregroundColor(PlantPotChrome.ink)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(FertilizerRecipe.catalog.prefix(4)) { recipe in
                        NavigationLink {
                            RecipeInformationView(recipe: recipe)
                                .environmentObject(batchStore)
                                .coversFertilizerTabBar()
                        } label: {
                            miniRecipe(recipe)
                        }
                        .buttonStyle(.plain)
                    }
                    NavigationLink {
                        ExploreRecipesView()
                            .environmentObject(batchStore)
                            .coversFertilizerTabBar()
                    } label: {
                        Text("See all")
                            .font(PlantPotChrome.heading(14))
                            .foregroundColor(PlantPotChrome.forest)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 40)
                            .background(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .fill(PlantPotChrome.card.opacity(0.96))
                            )
                    }
                    .buttonStyle(.plain)
                }
            }

            NavigationLink {
                IngredientPickerView()
                    .environmentObject(batchStore)
                    .coversFertilizerTabBar()
            } label: {
                HStack {
                    Text("Make from my ingredients")
                        .font(PlantPotChrome.heading(15))
                        .foregroundColor(PlantPotChrome.ink)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundColor(PlantPotChrome.muted)
                }
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(PlantPotChrome.card.opacity(0.96))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
        }
    }

    private func miniRecipe(_ recipe: FertilizerRecipe) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: recipe.symbol)
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(PlantPotChrome.forest)
                .frame(width: 44, height: 44)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(PlantPotChrome.sage.opacity(0.35))
                )
            Text(recipe.title)
                .font(PlantPotChrome.heading(14))
                .foregroundColor(PlantPotChrome.ink)
                .lineLimit(2)
                .frame(width: 140, alignment: .leading)
            Text(recipe.durationLabel)
                .font(PlantPotChrome.caption(11))
                .foregroundColor(PlantPotChrome.muted)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(PlantPotChrome.card.opacity(0.96))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
        )
    }

    private var activeBatchesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Active batches")
                .font(PlantPotChrome.heading(18))
                .foregroundColor(PlantPotChrome.ink)

            if batchStore.batches.isEmpty {
                emptyBatchesCard
            } else {
                ForEach(batchStore.batches) { batch in
                    NavigationLink {
                        BatchTimelineView(batchID: batch.id)
                            .environmentObject(batchStore)
                            .coversFertilizerTabBar()
                    } label: {
                        batchCard(batch)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var emptyBatchesCard: some View {
        VStack(spacing: 10) {
            Text("No active batches yet")
                .font(PlantPotChrome.heading(16))
                .foregroundColor(PlantPotChrome.ink)
            Text("Start a recipe to track steeping, curing, and feeding here.")
                .font(PlantPotChrome.body(14))
                .foregroundColor(PlantPotChrome.muted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(22)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(PlantPotChrome.card.opacity(0.96))
        )
    }

    private func batchCard(_ batch: ActiveBatch) -> some View {
        let days = max(1, Int(((100.0 - Double(batch.progress)) / 25.0).rounded()))
        return VStack(alignment: .leading, spacing: 10) {
            Text(batch.title)
                .font(PlantPotChrome.heading(16))
                .foregroundColor(PlantPotChrome.ink)
            Text("Ready in \(days) days")
                .font(PlantPotChrome.caption(12))
                .foregroundColor(PlantPotChrome.forest)
            ProgressView(value: Double(batch.progress), total: 100)
                .tint(PlantPotChrome.forest)
                .animation(.easeInOut(duration: 0.25), value: batch.progress)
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
        FertilizerView()
            .environmentObject(BatchStore())
            .environmentObject(GardenStore())
    }
}
