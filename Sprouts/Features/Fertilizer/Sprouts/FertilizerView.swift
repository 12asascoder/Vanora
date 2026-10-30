import SwiftUI

struct FertilizerView: View {
    @EnvironmentObject private var batchStore: BatchStore

    var body: some View {
        ZStack {
            Color(hex: 0xECF39E)
                .ignoresSafeArea()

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

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("Organic Fertilizer")
                .font(SproutsFont.display(size: 34, weight: .bold))
                .foregroundStyle(FertilizerPalette.navy)

            Spacer()
        }
    }

    // MARK: - Introduction Card

    private var introductionCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            introductionText
            makeFromIngredientsButton
            exploreRecipesButton
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .stroke(FertilizerPalette.borderGreen, lineWidth: 1)
        }
    }

    private var introductionText: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Your ingredients. Your plant's needs.")
                .font(SproutsFont.display(size: 22, weight: .bold))
                .foregroundStyle(FertilizerPalette.navy)

            Text("Turn everyday kitchen scraps into organic plant food.")
                .font(SproutsFont.display(size: 15))
                .foregroundStyle(FertilizerPalette.mutedGreen)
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
                .font(SproutsFont.display(size: 18, weight: .semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(16)
                .background(Color(hex: 0x0D631B))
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
                .font(SproutsFont.display(size: 16, weight: .semibold))
                .foregroundStyle(FertilizerPalette.green)
                .frame(maxWidth: .infinity)
                .padding(16)
                .background(Color(hex: 0xECF39E).opacity(0.25))
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Active Batches

    private var activeBatchesSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Your Active Batches")
                .font(SproutsFont.display(size: 20, weight: .bold))
                .foregroundStyle(FertilizerPalette.navy)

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

    // MARK: - Empty State

    private var emptyBatchesCard: some View {
        VStack(spacing: 10) {
            Image(systemName: "leaf")
                .font(SproutsFont.display(size: 30))
                .foregroundStyle(FertilizerPalette.green)

            Text("No active batches yet")
                .font(SproutsFont.display(size: 17, weight: .semibold))
                .foregroundStyle(FertilizerPalette.navy)

            Text("Start making fertilizer to track your progress here.")
                .font(SproutsFont.display(size: 15))
                .foregroundStyle(FertilizerPalette.mutedGreen)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 22))
    }

    // MARK: - Batch Card

    private func batchCard(_ batch: ActiveBatch) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            batchHeading(batch)
            batchProgressRow(batch)
            batchProgressBar(batch)
            batchFooter(batch)
        }
        .padding(18)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .overlay {
            RoundedRectangle(cornerRadius: 22)
                .stroke(FertilizerPalette.borderGreen, lineWidth: 1)
        }
    }

    private func batchHeading(_ batch: ActiveBatch) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(batch.title)
                .font(SproutsFont.display(size: 17, weight: .semibold))
                .foregroundStyle(FertilizerPalette.navy)
                .fixedSize(horizontal: false, vertical: true)

            Text(batch.stage)
                .font(SproutsFont.display(size: 15))
                .foregroundStyle(FertilizerPalette.mutedGreen)
        }
    }

    private func batchProgressRow(_ batch: ActiveBatch) -> some View {
        HStack {
            Text("Progress")
                .font(SproutsFont.display(size: 15))
                .foregroundStyle(FertilizerPalette.mutedGreen)

            Spacer()

            Text("\(batch.progress)%")
                .font(SproutsFont.display(size: 15, weight: .bold))
                .foregroundStyle(FertilizerPalette.green)
        }
    }

    private func batchProgressBar(_ batch: ActiveBatch) -> some View {
        ProgressView(value: Double(batch.progress), total: 100)
            .tint(FertilizerPalette.green)
    }

    private func batchFooter(_ batch: ActiveBatch) -> some View {
        HStack {
            Text(batch.started)
                .font(SproutsFont.display(size: 12))
                .foregroundStyle(FertilizerPalette.mutedGreen)

            Spacer()

            Text("View Progress")
                .font(SproutsFont.display(size: 12, weight: .semibold))
                .foregroundStyle(FertilizerPalette.green)
        }
    }
}

// MARK: - Color Palette

private enum FertilizerPalette {
    static let navy = Color(red: 0.10, green: 0.17, blue: 0.25)
    static let green = Color(red: 0.22, green: 0.43, blue: 0.25)
    static let mutedGreen = Color(red: 0.39, green: 0.47, blue: 0.39)
    static let borderGreen = Color(red: 0.84, green: 0.89, blue: 0.77)
}

// MARK: - Preview

#Preview {
    NavigationStack {
        FertilizerView()
            .environmentObject(BatchStore())
    }
}
