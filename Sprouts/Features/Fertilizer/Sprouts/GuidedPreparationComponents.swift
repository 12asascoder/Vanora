//
//  GuidedPreparationComponents.swift
//  Sprouts
//
//  Created by user@17 on 26/10/26.
//
import Foundation
import SwiftUI

struct PreparationHeader: View {
    let title: String
    let color: Color
    let onBack: () -> Void

    var body: some View {
        HStack {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(SproutsFont.display(size: 18, weight: .semibold))
                    .foregroundStyle(color)
                    .frame(width: 44, height: 44)
                    .background(.white)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Go back")

            Spacer()

            Text(title)
                .font(SproutsFont.display(size: 21, weight: .bold))
                .foregroundStyle(color)

            Spacer()

            Color.clear
                .frame(width: 44, height: 44)
        }
    }
}

struct PreparationRecipeCard: View {
    let recipe: FertilizerRecipe
    let stepCount: Int
    let green: Color
    let darkGreen: Color
    let paleGreen: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("YOUR RECIPE", systemImage: "leaf.fill")
                .font(SproutsFont.display(size: 11, weight: .bold))
                .foregroundStyle(green)

            Text(recipe.title)
                .font(SproutsFont.display(size: 25, weight: .bold))
                .foregroundStyle(darkGreen)

            Text(recipe.detail)
                .font(SproutsFont.display(size: 15))
                .foregroundStyle(.secondary)

            HStack {
                tag("\(stepCount) preparation steps")
                tag("Kitchen scraps")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(22)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }

    private func tag(_ title: String) -> some View {
        Text(title)
            .font(SproutsFont.display(size: 12, weight: .medium))
            .foregroundStyle(green)
            .padding(10)
            .background(paleGreen)
            .clipShape(Capsule())
    }
}

struct RecipePreparationStep: Identifiable {
    let id: Int
    let title: String
    let detail: String
    let icon: String
    let materials: [String]
}

struct PreparationInstructionCard: View {
    let step: RecipePreparationStep
    let stepNumber: Int
    let totalSteps: Int
    let isFinished: Bool
    let green: Color
    let darkGreen: Color
    let paleGreen: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("YOUR CURRENT STEP")
                    .font(SproutsFont.display(size: 11, weight: .bold))
                    .foregroundStyle(green)

                Spacer()

                Text(
                    isFinished
                        ? "Completed"
                        : "Step \(stepNumber) of \(totalSteps)"
                )
                .font(SproutsFont.display(size: 12, weight: .medium))
                .foregroundStyle(green)
            }

            Image(systemName: isFinished ? "checkmark.seal.fill" : step.icon)
                .font(SproutsFont.display(size: 48))
                .foregroundStyle(green)
                .frame(maxWidth: .infinity)
                .frame(height: 130)
                .background(paleGreen)
                .clipShape(RoundedRectangle(cornerRadius: 24))

            Text(isFinished ? "Preparation Complete!" : step.title)
                .font(SproutsFont.display(size: 23, weight: .bold))
                .foregroundStyle(darkGreen)

            Text(
                isFinished
                    ? "You have completed all four preparation steps."
                    : step.detail
            )
            .font(SproutsFont.display(size: 15))
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)

            if !isFinished {
                Label(
                    "Take your time with each step.",
                    systemImage: "lightbulb"
                )
                .font(SproutsFont.display(size: 13, weight: .medium))
                .foregroundStyle(green)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(paleGreen)
                .clipShape(RoundedRectangle(cornerRadius: 24))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(22)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }
}

struct PreparationMaterialsCard: View {
    let materials: [String]
    let darkGreen: Color
    let green: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("What You'll Need")
                .font(SproutsFont.display(size: 19, weight: .bold))
                .foregroundStyle(darkGreen)

            ForEach(materials, id: \.self) { item in
                Label(item, systemImage: "checkmark.circle")
                    .font(SproutsFont.display(size: 14))
                    .foregroundStyle(green)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(22)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }
}

struct PreparationNotesCard: View {
    @Binding var notes: String
    let darkGreen: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Batch Notes")
                .font(SproutsFont.display(size: 19, weight: .bold))
                .foregroundStyle(darkGreen)

            TextEditor(text: $notes)
                .font(SproutsFont.display(size: 14))
                .scrollContentBackground(.hidden)
                .frame(height: 80)
                .padding(8)
                .background(Color(red: 0.97, green: 0.95, blue: 0.95))
                .clipShape(RoundedRectangle(cornerRadius: 24))
        }
        .padding(20)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }
}

struct PreparationActionButtons: View {
    let isFinished: Bool
    let green: Color
    let darkGreen: Color
    let onPrimaryAction: () -> Void
    let onSaveAndLeave: () -> Void

    var body: some View {
        VStack(spacing: 8) {
            Button(action: onSaveAndLeave) {
                Text("Save & Leave")
                    .font(SproutsFont.display(size: 15, weight: .semibold))
                    .foregroundStyle(darkGreen.opacity(0.72))
                    .frame(maxWidth: .infinity, minHeight: 36)
            }

            Button(action: onPrimaryAction) {
                Text(isFinished ? "Finish Preparation" : "Mark as Complete")
                    .font(SproutsFont.display(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 58)
                    .background(green, in: Capsule())
                    .shadow(color: green.opacity(0.18), radius: 8, y: 4)
            }
        }
        .buttonStyle(.plain)
    }
}
