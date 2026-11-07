import SwiftUI

struct FertilizerView: View {
    @EnvironmentObject private var batchStore: BatchStore
    @EnvironmentObject private var gardenStore: GardenStore

    var body: some View {
        ZStack {
            // Fertiliser: garden framed on the station, but plants stay still (no sprout in/out).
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
        VStack(alignment: .leading, spacing: 6) {
            Text("Fertiliser")
                .font(PlantPotChrome.title(28))
                .foregroundColor(PlantPotChrome.ink)
            Text("Kitchen scraps into plant food.")
                .font(PlantPotChrome.body(14))
                .foregroundColor(PlantPotChrome.muted)
        }
    }

    private var exploreSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Explore recipes")
                .font(PlantPotChrome.heading(18))
                .foregroundColor(PlantPotChrome.ink)

            VStack(spacing: 12) {
                NavigationLink {
                    IngredientPickerView()
                        .environmentObject(batchStore)
                        .coversFertilizerTabBar()
                } label: {
                    exploreRow(
                        title: "Make from my ingredients",
                        subtitle: "Match scraps to a recipe"
                    )
                }
                .buttonStyle(.plain)

                NavigationLink {
                    ExploreRecipesView()
                        .environmentObject(batchStore)
                        .coversFertilizerTabBar()
                } label: {
                    exploreRow(
                        title: "Browse all recipes",
                        subtitle: "Compost, teas, and powders"
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func exploreRow(title: String, subtitle: String) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(PlantPotChrome.sage.opacity(0.4))
                    .frame(width: 48, height: 48)
                MiniLeafGlyph()
                    .fill(PlantPotChrome.forest)
                    .frame(width: 18, height: 20)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(PlantPotChrome.heading(15))
                    .foregroundColor(PlantPotChrome.ink)
                Text(subtitle)
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(PlantPotChrome.muted)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(PlantPotChrome.card.opacity(0.96))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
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
        VStack(alignment: .leading, spacing: 12) {
            Text(batch.title)
                .font(PlantPotChrome.heading(16))
                .foregroundColor(PlantPotChrome.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(batch.stage)
                .font(PlantPotChrome.body(14))
                .foregroundColor(PlantPotChrome.muted)
            ProgressView(value: Double(batch.progress), total: 100)
                .tint(PlantPotChrome.forest)
            HStack {
                Text(batch.started)
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(PlantPotChrome.muted)
                Spacer()
                Text("\(batch.progress)%")
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(PlantPotChrome.forest)
            }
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

private struct MiniLeafGlyph: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.minY), control: CGPoint(x: rect.minX, y: rect.midY))
        path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.maxY), control: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}

#Preview {
    NavigationStack {
        FertilizerView()
            .environmentObject(BatchStore())
            .environmentObject(GardenStore())
    }
}
