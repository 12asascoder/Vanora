//  PersonalizedPreparationView.swift
//  Sprouts
//  Created by user@17 on 23/10/26.
import SwiftUI

struct PersonalizedPreparationView: View {
    let ingredients: [String]
    var existingBatchID: String?

    @EnvironmentObject private var batchStore: BatchStore
    @Environment(\.dismiss) private var dismiss

    @State private var completedSteps: Set<Int> = []
    @State private var notes = ""
    @State private var savedBatchID: String?
    @State private var generatedBatchID = UUID().uuidString
    @State private var didRestore = false

    private let lime = Color(red: 0.91, green: 0.95, blue: 0.61)
    private let green = Color(red: 0.12, green: 0.46, blue: 0.17)
    private let darkGreen = Color(red: 0.10, green: 0.23, blue: 0.14)
    private let mutedGreen = Color(red: 0.40, green: 0.46, blue: 0.39)

    private let steps: [PreparationStep] = [
        PreparationStep(
            title: "Sort Your Ingredients",
            detail: "Separate your selected kitchen scraps. Remove plastic, labels, and contaminated material.",
            icon: "leaf"
        ),
        PreparationStep(
            title: "Prepare the Scraps",
            detail: "Chop suitable fruit and vegetable scraps into smaller pieces. "
                + "Keep coffee grounds and dry materials separate.",
            icon: "scissors"
        ),
        PreparationStep(
            title: "Choose Your Preparation Method",
            detail: "Review the ingredients and select a suitable composting "
                + "or plant-nutrition method before combining anything.",
            icon: "checklist"
        ),
        PreparationStep(
            title: "Prepare Your Mixture",
            detail: "Combine compatible ingredients using a suitable method. "
                + "Avoid adding an unverified mixture directly to plant roots.",
            icon: "drop"
        ),
        PreparationStep(
            title: "Label and Record",
            detail: "Record your ingredients, preparation date, and method "
                + "so you can track the batch and its progress.",
            icon: "bookmark"
        )
    ]

    // MARK: - Batch Identity

    private var batchID: String {
        savedBatchID ?? existingBatchID ?? generatedBatchID
    }

    private var savedBatch: ActiveBatch? {
        batchStore.batch(withID: batchID)
    }

    private var batchTitle: String {
        if let savedBatch {
            return savedBatch.title
        }

        let count = batchStore.batches.filter {
            $0.preparationType == .custom
        }.count

        return "Custom Ingredient Blend \(count + 1)"
    }

    // MARK: - Progress

    private var progress: Double {
        Double(completedSteps.count) / Double(steps.count)
    }

    private var currentStepIndex: Int {
        steps.indices.first {
            !completedSteps.contains($0)
        } ?? steps.count - 1
    }

    private var allStepsCompleted: Bool {
        completedSteps.count == steps.count
    }

    // MARK: - Main View

    var body: some View {
        ZStack {
            lime.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    progressCard
                    instructionCard
                    notesCard
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 8)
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
        .onAppear(perform: restoreBatchIfAvailable)
        .onChange(of: completedSteps) { _, _ in
            saveIfAlreadySaved()
        }
        .onChange(of: notes) { _, _ in
            saveIfAlreadySaved()
        }
    }

    // MARK: - UI Sections

    private var header: some View {
        PersonalizedPreparationHeader(darkGreen: darkGreen) {
            dismiss()
        }
    }

    private var progressCard: some View {
        PreparationProgressCard(
            progress: progress,
            completedCount: completedSteps.count,
            totalCount: steps.count,
            lime: lime,
            green: green,
            darkGreen: darkGreen,
            mutedGreen: mutedGreen
        )
    }

    private var instructionCard: some View {
        PersonalizedPreparationStepCard(
            step: steps[currentStepIndex],
            stepNumber: currentStepIndex + 1,
            totalSteps: steps.count,
            isCompleted: completedSteps.contains(currentStepIndex),
            lime: lime,
            green: green,
            darkGreen: darkGreen,
            mutedGreen: mutedGreen
        )
    }

    private var notesCard: some View {
        PersonalizedPreparationNotesCard(
            notes: $notes,
            lime: lime,
            darkGreen: darkGreen,
            mutedGreen: mutedGreen
        )
    }

    private var actionButtons: some View {
        PersonalizedPreparationActionButtons(
            allStepsCompleted: allStepsCompleted,
            darkGreen: darkGreen,
            green: green,
            onMarkComplete: markCurrentStepComplete,
            onSaveAndLeave: saveBatchAndLeave
        )
    }

    // MARK: - Step Actions

    private func markCurrentStepComplete() {
        if allStepsCompleted {
            saveBatchAndLeave()
        } else {
            completedSteps.insert(currentStepIndex)
        }
    }

    // MARK: - Restore Batch

    private func restoreBatchIfAvailable() {
        guard !didRestore else {
            return
        }

        didRestore = true

        guard let batch = batchStore.batch(withID: batchID) else {
            return
        }

        savedBatchID = batch.id
        completedSteps = Set(batch.completedSteps)
        notes = batch.notes
    }

    // MARK: - Save Progress

    private func saveIfAlreadySaved() {
        guard savedBatch != nil else {
            return
        }

        saveProgress()
    }

    private func saveProgress() {
        let stableBatchID = batchID
        savedBatchID = stableBatchID

        let details = BatchSaveDetails(
            id: stableBatchID,
            title: batchTitle,
            ingredientNames: ingredients,
            completedSteps: completedSteps,
            totalSteps: steps.count,
            notes: notes,
            preparationType: PreparationType.custom
        )

        batchStore.saveBatch(details)
    }

    private func saveBatchAndLeave() {
        saveProgress()
        dismiss()
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        PersonalizedPreparationView(
            ingredients: [
                "Banana Peels",
                "Coffee Grounds",
                "Vegetable Peels"
            ]
        )
        .environmentObject(BatchStore())
    }
}
