import SwiftUI

struct GuidedPreparationView: View {
    let recipe: FertilizerRecipe
    var existingBatchID: String?

    @EnvironmentObject private var batchStore: BatchStore
    @Environment(\.dismiss) private var dismiss

    @State private var stepIndex = 0
    @State private var completedSteps: Set<Int> = []
    @State private var savedBatchID: String?
    @State private var showReady = false

    private var steps: [FertilizerPrepStep] { recipe.steps }
    private var step: FertilizerPrepStep { steps[min(stepIndex, max(steps.count - 1, 0))] }

    private var batchID: String {
        savedBatchID ?? existingBatchID ?? "recipe-\(recipe.id)"
    }

    private var labels: [String] {
        ["Collect", "Soak", "Steep", "Strain", "Feed"]
    }

    var body: some View {
        Group {
            if showReady {
                readyScreen
                    .transition(.opacity)
            } else {
                prepScreen
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: showReady)
        .background(PlantPotChrome.cream.ignoresSafeArea())
        .navigationBarBackButtonHidden()
        .toolbar(.hidden, for: .navigationBar)
        .coversFertilizerTabBar()
        .onAppear(perform: restore)
    }

    private var prepScreen: some View {
        VStack(spacing: 0) {
            HStack {
                SproutBackButton {
                    saveProgress()
                    dismiss()
                }
                Text(recipe.title)
                    .font(PlantPotChrome.heading(17))
                    .foregroundColor(PlantPotChrome.ink)
                    .lineLimit(1)
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)

            stepper
                .padding(.horizontal, 16)
                .padding(.vertical, 14)

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(step.title)
                        .font(PlantPotChrome.title(26))
                        .foregroundColor(PlantPotChrome.ink)

                    doDontCard(isDo: true, items: step.dos)
                    doDontCard(isDo: false, items: step.donts)

                    if let hours = step.waitHours {
                        waitCard(hours: hours)
                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }
                }
                .padding(20)
                .padding(.bottom, 120)
                .animation(.easeInOut(duration: 0.25), value: stepIndex)
            }

            bottomBar
        }
    }

    private var stepper: some View {
        HStack(spacing: 0) {
            ForEach(0..<min(labels.count, steps.count), id: \.self) { index in
                let done = completedSteps.contains(index) || index < stepIndex
                let current = index == stepIndex
                VStack(spacing: 6) {
                    ZStack {
                        Circle()
                            .fill(done || current ? PlantPotChrome.forest : PlantPotChrome.card)
                            .frame(width: 22, height: 22)
                        if done {
                            Image(systemName: "checkmark")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.white)
                        } else if current {
                            Circle().fill(Color.white).frame(width: 8, height: 8)
                        }
                    }
                    Text(labels[index])
                        .font(PlantPotChrome.caption(10))
                        .foregroundColor(current ? PlantPotChrome.ink : PlantPotChrome.muted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .frame(maxWidth: .infinity)
                .animation(.easeInOut(duration: 0.25), value: stepIndex)
            }
        }
    }

    private func doDontCard(isDo: Bool, items: [String]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(isDo ? "Do" : "Don’t")
                .font(PlantPotChrome.heading(15))
                .foregroundColor(isDo ? PlantPotChrome.forest : SproutTheme.danger)
            ForEach(items, id: \.self) { item in
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: isDo ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundColor(isDo ? PlantPotChrome.forest : SproutTheme.danger)
                    Text(item)
                        .font(PlantPotChrome.body(14))
                        .foregroundColor(PlantPotChrome.ink)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(
                    isDo
                        ? PlantPotChrome.sage.opacity(0.28)
                        : SproutTheme.danger.opacity(0.12)
                )
        )
    }

    private func waitCard(hours: Int) -> some View {
        let days = hours / 24
        let rem = hours % 24
        let label = days > 0 ? "\(days) d \(rem) h" : "\(hours) h"
        return HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .font(PlantPotChrome.heading(20))
                    .foregroundColor(PlantPotChrome.ink)
                Text("We’ll remind you.")
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(PlantPotChrome.muted)
            }
            Spacer()
            Image(systemName: "clock")
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(PlantPotChrome.forest)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(PlantPotChrome.card.opacity(0.96))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
        )
    }

    private var bottomBar: some View {
        HStack(spacing: 12) {
            if stepIndex > 0 {
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        stepIndex -= 1
                    }
                } label: {
                    Text("Back to step \(stepIndex)")
                        .font(PlantPotChrome.heading(14))
                        .foregroundColor(PlantPotChrome.forest)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Capsule().fill(PlantPotChrome.card))
                        .overlay(Capsule().stroke(PlantPotChrome.forest.opacity(0.25), lineWidth: 1))
                }
                .buttonStyle(.plain)
            }

            Button {
                markDone()
            } label: {
                Text(stepIndex >= steps.count - 1 ? "Finish" : "Mark as done")
                    .font(PlantPotChrome.heading(15))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Capsule().fill(PlantPotChrome.forest))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(PlantPotChrome.cream.ignoresSafeArea(edges: .bottom))
    }

    private var readyScreen: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 52))
                .foregroundColor(PlantPotChrome.forest)
            Text("Your \(recipe.title.lowercased()) is ready")
                .font(PlantPotChrome.title(26))
                .foregroundColor(PlantPotChrome.ink)
                .multilineTextAlignment(.center)
            Text(recipe.readyTip)
                .font(PlantPotChrome.body(15))
                .foregroundColor(PlantPotChrome.muted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
            Spacer()
            Button {
                batchStore.shouldReturnHome = true
                dismiss()
            } label: {
                Text("Back to fertiliser")
                    .font(PlantPotChrome.heading(16))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Capsule().fill(PlantPotChrome.forest))
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 20)
            .padding(.bottom, 28)
        }
        .padding(20)
    }

    private func markDone() {
        withAnimation(.easeInOut(duration: 0.25)) {
            completedSteps.insert(step.id)
            saveProgress()
            if stepIndex >= steps.count - 1 {
                showReady = true
            } else {
                stepIndex += 1
            }
        }
        Haptics.success()
    }

    private func saveProgress() {
        let details = BatchSaveDetails(
            id: batchID,
            title: recipe.title,
            ingredientNames: recipe.youNeed,
            completedSteps: completedSteps,
            totalSteps: steps.count,
            notes: "",
            preparationType: .recipe
        )
        batchStore.saveBatch(details)
        savedBatchID = batchID
    }

    private func restore() {
        guard let batch = batchStore.batch(withID: batchID) else { return }
        completedSteps = Set(batch.completedSteps)
        stepIndex = min(
            completedSteps.count,
            max(steps.count - 1, 0)
        )
        if completedSteps.count >= steps.count {
            showReady = true
        }
    }
}

#Preview {
    NavigationStack {
        GuidedPreparationView(recipe: FertilizerRecipe.catalog[0])
            .environmentObject(BatchStore())
    }
}
