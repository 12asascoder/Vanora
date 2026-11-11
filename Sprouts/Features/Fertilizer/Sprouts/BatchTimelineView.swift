import SwiftUI

struct BatchTimelineView: View {
    var batchID: String?
    @EnvironmentObject private var batchStore: BatchStore
    @Environment(\.dismiss) private var dismiss

    @State private var moisture: Double = 0.62
    @State private var temperature: Double = 0.48
    @State private var weeklyDone = false
    @State private var showResumeScreen = false

    private var selectedBatch: ActiveBatch? {
        if let batchID {
            return batchStore.batch(withID: batchID)
        }
        return batchStore.batches.first
    }

    private var daysReady: Int {
        guard let progress = selectedBatch?.progress else { return 4 }
        return max(1, Int(((100.0 - Double(progress)) / 25.0).rounded()))
    }

    var body: some View {
        ZStack {
            PlantPotChrome.cream.ignoresSafeArea()
            if let batch = selectedBatch {
                content(batch)
            } else {
                Text("This batch is no longer available.")
                    .font(PlantPotChrome.body(15))
                    .foregroundColor(PlantPotChrome.muted)
            }
        }
        .navigationBarBackButtonHidden()
        .toolbar(.hidden, for: .navigationBar)
        .coversFertilizerTabBar()
        .navigationDestination(isPresented: $showResumeScreen) {
            resumeDestination
        }
    }

    private func content(_ batch: ActiveBatch) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    SproutBackButton { dismiss() }
                    Text(batch.title)
                        .font(PlantPotChrome.title(24))
                        .foregroundColor(PlantPotChrome.ink)
                        .lineLimit(1)
                    Spacer()
                }

                Text("Ready in \(daysReady) days")
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(PlantPotChrome.forest)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(PlantPotChrome.sage.opacity(0.35)))

                meter(title: "Moisture", value: moisture, tint: PlantPotChrome.recovering)
                meter(title: "Temperature", value: temperature, tint: PlantPotChrome.needsCare)

                VStack(alignment: .leading, spacing: 10) {
                    Text(batch.title.lowercased().contains("worm")
                         ? "Feed them weekly"
                         : "Turn it once a week")
                        .font(PlantPotChrome.heading(16))
                        .foregroundColor(PlantPotChrome.ink)
                    Text(batch.stage)
                        .font(PlantPotChrome.body(14))
                        .foregroundColor(PlantPotChrome.muted)
                    Button {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            weeklyDone = true
                            moisture = min(1, moisture + 0.05)
                            temperature = min(1, temperature + 0.03)
                        }
                        Haptics.success()
                    } label: {
                        Text(weeklyDone ? "Done for this week" : "Mark as done")
                            .font(PlantPotChrome.heading(15))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                Capsule().fill(
                                    weeklyDone
                                        ? PlantPotChrome.forest.opacity(0.45)
                                        : PlantPotChrome.forest
                                )
                            )
                    }
                    .buttonStyle(.plain)
                    .disabled(weeklyDone)
                }
                .padding(16)
                .background(cardFill)
                .overlay(cardStroke)

                Button {
                    showResumeScreen = true
                } label: {
                    Text("Continue preparation")
                        .font(PlantPotChrome.heading(15))
                        .foregroundColor(PlantPotChrome.forest)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Capsule().fill(PlantPotChrome.card))
                        .overlay(
                            Capsule().stroke(PlantPotChrome.forest.opacity(0.25), lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
            }
            .padding(20)
        }
    }

    private func meter(title: String, value: Double, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(PlantPotChrome.heading(15))
                    .foregroundColor(PlantPotChrome.ink)
                Spacer()
                Text("\(Int(value * 100))%")
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(PlantPotChrome.muted)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(PlantPotChrome.sage.opacity(0.25))
                    Capsule()
                        .fill(tint)
                        .frame(width: geo.size.width * value)
                        .animation(.easeInOut(duration: 0.25), value: value)
                }
            }
            .frame(height: 10)
        }
        .padding(16)
        .background(cardFill)
        .overlay(cardStroke)
    }

    @ViewBuilder
    private var resumeDestination: some View {
        if let batch = selectedBatch {
            if batch.preparationType == .custom {
                PersonalizedPreparationView(
                    ingredients: batch.ingredientNames,
                    existingBatchID: batch.id
                )
                .environmentObject(batchStore)
            } else {
                let recipeID = batch.id.replacingOccurrences(of: "recipe-", with: "")
                GuidedPreparationView(
                    recipe: FertilizerRecipe.recipe(id: recipeID) ?? FertilizerRecipe.catalog[0],
                    existingBatchID: batch.id
                )
                .environmentObject(batchStore)
            }
        }
    }

    private var cardFill: some View {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
            .fill(PlantPotChrome.card.opacity(0.96))
    }

    private var cardStroke: some View {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
            .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
    }
}

#Preview {
    NavigationStack {
        BatchTimelineView()
            .environmentObject(BatchStore())
    }
}
