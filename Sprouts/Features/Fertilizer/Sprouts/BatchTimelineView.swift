//
//  BatchTimelineView.swift
//  Sprouts
//
//  Created by user@17 on 23/10/26.
//
import SwiftUI

struct BatchTimelineView: View {
    var batchID: String?
    @EnvironmentObject private var batchStore: BatchStore
    @Environment(\.dismiss) private var dismiss

    @State private var notes = ""
    @State private var showSavedMessage = false
    @State private var didRestore = false
    @State private var showResumeScreen = false

    private var selectedBatch: ActiveBatch? {
        if let batchID {
            return batchStore.batch(withID: batchID)
        }

        return batchStore.batches.first
    }

    private var totalSteps: Int {
        max(selectedBatch?.totalSteps ?? 1, 1)
    }

    private var completedStepNumbers: Set<Int> {
        Set(selectedBatch?.completedSteps ?? [])
    }

    private var currentStepNumber: Int? {
        (0..<totalSteps)
            .first { !completedStepNumbers.contains($0) }
            .map { $0 + 1 }
    }

    private var resumeTitle: String {
        guard let currentStepNumber else {
            return "Completed"
        }

        return "Step \(currentStepNumber)"
    }

    var body: some View {
        ZStack {
            BatchTimelinePalette.lime
                .ignoresSafeArea()

            if let batch = selectedBatch {
                timelineContent(for: batch)
            } else {
                emptyState
            }
        }
        .preferredColorScheme(.light)
        .navigationBarBackButtonHidden()
        .toolbar(.hidden, for: .navigationBar)
        .toolbarVisibility(.hidden, for: .navigationBar)
        .toolbarVisibility(.hidden, for: .tabBar)
        .coversFertilizerTabBar()
        .onAppear(perform: restoreNotes)
        .navigationDestination(isPresented: $showResumeScreen) {
            resumeDestination
        }
        .alert("Progress Saved", isPresented: $showSavedMessage) {
            Button("Continue", role: .cancel) {}
        } message: {
            Text("Your batch progress and notes have been saved.")
        }
    }

    // MARK: - Main Content

    private func timelineContent(for batch: ActiveBatch) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                navigationHeader

                BatchSummaryCard(
                    batch: batch,
                    currentStepNumber: currentStepNumber,
                    totalSteps: totalSteps
                )

                BatchIngredientsCard(
                    ingredients: batch.ingredientNames
                )

                BatchStagesCard(
                    totalSteps: totalSteps,
                    completedSteps: completedStepNumbers,
                    currentStepNumber: currentStepNumber
                )

                BatchNotesCard(notes: $notes) {
                    saveProgress()
                    showSavedMessage = true
                }

                resumeButton
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "leaf")
                .font(SproutsFont.display(size: 44))
                .foregroundStyle(BatchTimelinePalette.green)

            Text("No Batch Selected")
                .font(SproutsFont.display(size: 23, weight: .bold))
                .foregroundStyle(BatchTimelinePalette.darkGreen)

            Text(
                "Start preparing a fertilizer blend to track its progress here."
            )
            .font(SproutsFont.display(size: 15))
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)

            Button("Go Back") {
                dismiss()
            }
            .font(SproutsFont.display(size: 16, weight: .medium))
            .buttonStyle(.borderedProminent)
            .tint(BatchTimelinePalette.green)
        }
        .padding(30)
    }

    // MARK: - Header

    private var navigationHeader: some View {
        HStack {
            Button {
                saveProgress()
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(
                        SproutsFont.display(
                            size: 18,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(BatchTimelinePalette.darkGreen)
                    .frame(width: 46, height: 46)
                    .background(.white.opacity(0.75))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Go back")

            Spacer()

            Text("Batch Timeline")
                .font(SproutsFont.display(size: 23, weight: .bold))
                .foregroundStyle(BatchTimelinePalette.darkGreen)

            Spacer()

            Color.clear
                .frame(width: 46, height: 46)
        }
        .padding(.bottom, 8)
    }

    // MARK: - Resume

    private var resumeButton: some View {
        Button {
            saveProgress()

            if currentStepNumber != nil {
                showResumeScreen = true
            } else {
                showSavedMessage = true
            }
        } label: {
            HStack(spacing: 10) {
                Text(
                    currentStepNumber == nil
                        ? "Preparation Complete"
                        : "Resume \(resumeTitle)"
                )

                Image(
                    systemName: currentStepNumber == nil
                        ? "checkmark"
                        : "arrow.right"
                )
            }
            .font(SproutsFont.display(size: 16, weight: .semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(BatchTimelinePalette.green)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .disabled(currentStepNumber == nil)
        .opacity(currentStepNumber == nil ? 0.7 : 1)
    }

    // MARK: - Resume Destination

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
                GuidedPreparationView(
                    recipe: FertilizerRecipe(
                        id: batch.id,
                        title: batch.title,
                        detail: "Continue preparing your saved fertilizer recipe.",
                        symbol: "leaf.fill",
                        ingredientIDs: Set(batch.ingredientNames)
                    ),
                    existingBatchID: batch.id
                )
                .environmentObject(batchStore)
            }
        } else {
            Text("This batch is no longer available.")
                .font(SproutsFont.display(size: 15))
        }
    }

    // MARK: - Persistence

    private func restoreNotes() {
        guard !didRestore else {
            return
        }

        notes = selectedBatch?.notes ?? ""
        didRestore = true
    }

    private func saveProgress() {
        guard let batch = selectedBatch else {
            return
        }

        batchStore.saveBatch(
            BatchSaveDetails(
                id: batch.id,
                title: batch.title,
                ingredientNames: batch.ingredientNames,
                completedSteps: completedStepNumbers,
                totalSteps: totalSteps,
                notes: notes,
                preparationType: batch.preparationType
            )
        )
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        BatchTimelineView()
            .environmentObject(BatchStore())
    }
}
