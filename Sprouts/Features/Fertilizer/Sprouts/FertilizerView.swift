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
                washOpacity: 0.5
            )

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    header
                    introductionCard
                    activeBatchesSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 24)
            }
        }
        .preferredColorScheme(.light)
        .navigationBarBackButtonHidden()
        .toolbar(.hidden, for: .navigationBar)
    }

    private var header: some View {
        HStack {
            Text("Organic Fertilizer")
                .font(GardenType.serifTitle(30))
                .foregroundColor(Palette.ink)
            Spacer()
        }
    }

    private var introductionCard: some View {
        GardenPanel(cornerRadius: 18) {
            VStack(alignment: .leading, spacing: 16) {
                introductionText
                makeFromIngredientsButton
                exploreRecipesButton
            }
            .padding(22)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var introductionText: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Your ingredients. Your plant's needs.")
                .font(GardenType.serifHeading(20))
                .foregroundColor(Palette.ink)

            Text("Turn everyday kitchen scraps into organic plant food.")
                .font(GardenType.roundedBody(15))
                .foregroundColor(Palette.ink.opacity(0.65))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var makeFromIngredientsButton: some View {
        NavigationLink {
            IngredientPickerView()
                .environmentObject(batchStore)
                .coversFertilizerTabBar()
        } label: {
            Text("Make from My Ingredients")
                .font(GardenType.roundedBold(16))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(16)
                .background(Palette.terracotta)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private var exploreRecipesButton: some View {
        NavigationLink {
            ExploreRecipesView()
                .environmentObject(batchStore)
                .coversFertilizerTabBar()
        } label: {
            Text("Explore Fertilizer Recipes")
                .font(GardenType.roundedBold(15))
                .foregroundColor(Palette.terracotta)
                .frame(maxWidth: .infinity)
                .padding(16)
                .background(Palette.peach.opacity(0.35))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(Palette.woodLight.opacity(0.6), lineWidth: 0.7))
        }
        .buttonStyle(.plain)
    }

    private var activeBatchesSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Your Active Batches")
                .font(GardenType.serifHeading(20))
                .foregroundColor(Palette.ink)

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
        GardenPanel(cornerRadius: 18) {
            VStack(spacing: 10) {
                MiniLeafGlyph()
                    .stroke(Palette.terracotta, style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
                    .frame(width: 28, height: 30)
                    .accessibilityHidden(true)

                Text("No active batches yet")
                    .font(GardenType.serifHeading(17))
                    .foregroundColor(Palette.ink)

                Text("Start making fertilizer to track your progress here.")
                    .font(GardenType.roundedBody(15))
                    .foregroundColor(Palette.ink.opacity(0.65))
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(24)
        }
    }

    private func batchCard(_ batch: ActiveBatch) -> some View {
        GardenPanel(cornerRadius: 18) {
            VStack(alignment: .leading, spacing: 14) {
                batchHeading(batch)
                batchProgressRow(batch)
                batchProgressBar(batch)
                batchFooter(batch)
            }
            .padding(18)
        }
    }

    private func batchHeading(_ batch: ActiveBatch) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(batch.title)
                .font(GardenType.serifHeading(16))
                .foregroundColor(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)

            Text(batch.stage)
                .font(GardenType.roundedBody(14))
                .foregroundColor(Palette.ink.opacity(0.65))
        }
    }

    private func batchProgressRow(_ batch: ActiveBatch) -> some View {
        HStack {
            Text("Progress")
                .font(GardenType.roundedBody(14))
                .foregroundColor(Palette.ink.opacity(0.65))

            Spacer()

            Text("\(batch.progress)%")
                .font(GardenType.roundedBold(14))
                .foregroundColor(Palette.terracotta)
        }
    }

    private func batchProgressBar(_ batch: ActiveBatch) -> some View {
        ProgressView(value: Double(batch.progress), total: 100)
            .tint(Palette.terracotta)
    }

    private func batchFooter(_ batch: ActiveBatch) -> some View {
        HStack {
            Text(batch.started)
                .font(GardenType.roundedCaption(12))
                .foregroundColor(Palette.ink.opacity(0.55))

            Spacer()

            Text("View Progress")
                .font(GardenType.roundedCaption(12))
                .foregroundColor(Palette.terracotta)
        }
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
