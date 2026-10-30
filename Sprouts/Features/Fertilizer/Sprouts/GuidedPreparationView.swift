import SwiftUI

struct RecipePreparationStep: Identifiable {
    let id: Int
    let title: String
    let detail: String
    let icon: String
    let materials: [String]
}

private enum PreparationSteps {
    static let all: [RecipePreparationStep] = [
        RecipePreparationStep(
            id: 0,
            title: "Rinse & Cleanse Shells",
            detail: "Rinse eggshells with clean water to remove leftover residue.",
            icon: "drop.fill",
            materials: ["Eggshells", "Clean water", "Small bowl"]
        ),
        RecipePreparationStep(
            id: 1,
            title: "Dry Completely",
            detail: "Spread the shells on a clean tray and let them dry.",
            icon: "sun.max.fill",
            materials: ["Clean eggshells", "Drying tray"]
        ),
        RecipePreparationStep(
            id: 2,
            title: "Pulverize into Powder",
            detail: "Grind dry shells into a fine powder. Handle sharp fragments carefully.",
            icon: "circle.grid.3x3.fill",
            materials: ["Dried shells", "Mortar or grinder"]
        ),
        RecipePreparationStep(
            id: 3,
            title: "Infuse or Top-Dress",
            detail: "Mix a small amount of powder into compost or soil. Eggshells release calcium slowly.",
            icon: "leaf.fill",
            materials: ["Eggshell powder", "Compost or soil"]
        )
    ]
}

struct GuidedPreparationView: View {
    let recipe: FertilizerRecipe
    var existingBatchID: String?

    @EnvironmentObject private var batchStore: BatchStore
    @Environment(\.dismiss) private var dismiss

    @State private var completedSteps: Set<Int> = []
    @State private var notes = ""
    @State private var showSaved = false
    @State private var savedBatchID: String?

    private let lime = Color(red: 0.91, green: 0.95, blue: 0.61)
    private let green = Color(red: 0.12, green: 0.46, blue: 0.17)
    private let darkGreen = Color(red: 0.10, green: 0.23, blue: 0.14)
    private let paleGreen = Color(red: 0.91, green: 0.95, blue: 0.88)

    private var steps: [RecipePreparationStep] {
        PreparationSteps.all
    }

    private var batchID: String {
        savedBatchID ?? existingBatchID ?? "recipe-\(recipe.id)"
    }

    private var batchIngredients: [String] {
        batchStore.batch(withID: batchID)?.ingredientNames ?? [recipe.title]
    }

    private var currentIndex: Int {
        steps.firstIndex { !completedSteps.contains($0.id) }
            ?? steps.count - 1
    }

    private var isFinished: Bool {
        completedSteps.count == steps.count
    }

    private var progress: Double {
        Double(completedSteps.count) / Double(steps.count)
    }

    var body: some View {
        ZStack {
            lime.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    header
                    recipeCard
                    progressCard
                    instructionCard
                    materialsCard
                    notesCard
                }
                .padding(20)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                actionButtons
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 8)
                    .frame(maxWidth: .infinity)
                    .background(lime.ignoresSafeArea(edges: .bottom))
            }
        }
        .preferredColorScheme(.light)
        .navigationBarBackButtonHidden()
        .toolbar(.hidden, for: .navigationBar)
        .toolbarVisibility(.hidden, for: .navigationBar)
        .toolbarVisibility(.hidden, for: .tabBar)
        .coversFertilizerTabBar()
        .onAppear(perform: restoreProgress)
        .onChange(of: completedSteps) { _, _ in
            saveProgress()
        }
        .onChange(of: notes) { _, _ in
            saveProgress()
        }
        .alert("Progress Saved", isPresented: $showSaved) {
            Button("Continue", role: .cancel) {
                dismiss()
            }
        } message: {
            Text("Your preparation has been saved to Active Batches.")
        }
    }

    private var header: some View {
        PreparationHeader(
            title: "Guided Preparation",
            color: darkGreen,
            onBack: {
                saveProgress()
                dismiss()
            }
        )
    }

    private var recipeCard: some View {
        PreparationRecipeCard(
            recipe: recipe,
            stepCount: steps.count,
            green: green,
            darkGreen: darkGreen,
            paleGreen: paleGreen
        )
    }

    private var progressCard: some View {
        PreparationProgressCard(
            progress: progress,
            completedCount: completedSteps.count,
            totalCount: steps.count,
            lime: lime,
            green: green,
            darkGreen: darkGreen,
            mutedGreen: darkGreen.opacity(0.65)
        )
    }

    private var instructionCard: some View {
        PreparationInstructionCard(
            step: steps[currentIndex],
            stepNumber: currentIndex + 1,
            totalSteps: steps.count,
            isFinished: isFinished,
            green: green,
            darkGreen: darkGreen,
            paleGreen: paleGreen
        )
    }

    private var materialsCard: some View {
        PreparationMaterialsCard(
            materials: steps[currentIndex].materials,
            darkGreen: darkGreen,
            green: green
        )
    }

    private var notesCard: some View {
        PreparationNotesCard(notes: $notes, darkGreen: darkGreen)
    }

    private var actionButtons: some View {
        PreparationActionButtons(
            isFinished: isFinished,
            green: green,
            darkGreen: darkGreen,
            onPrimaryAction: {
                if isFinished {
                    saveBatch()
                } else {
                    completedSteps.insert(currentIndex)
                }
            },
            onSaveAndLeave: saveBatch
        )
    }

    private func restoreProgress() {
        guard let batch = batchStore.batch(withID: batchID) else {
            notes = ""
            return
        }

        savedBatchID = batch.id
        completedSteps = Set(batch.completedSteps)
        notes = batch.notes
    }

    private func saveProgress() {
        batchStore.saveBatch(
            BatchSaveDetails(
                id: batchID,
                title: recipe.title,
                ingredientNames: batchIngredients,
                completedSteps: completedSteps,
                totalSteps: steps.count,
                notes: notes,
                preparationType: PreparationType.recipe
            )
        )
    }

    private func saveBatch() {
        saveProgress()
        showSaved = true
    }
}

#Preview {
    NavigationStack {
        GuidedPreparationView(
            recipe: FertilizerRecipe(
                id: "eggshell",
                title: "Eggshell Calcium Solution",
                detail: "Prepare eggshells for a calcium-focused plant amendment.",
                symbol: "circle.grid.2x2.fill",
                ingredientIDs: ["eggshell"]
            )
        )
        .environmentObject(BatchStore())
    }
}
