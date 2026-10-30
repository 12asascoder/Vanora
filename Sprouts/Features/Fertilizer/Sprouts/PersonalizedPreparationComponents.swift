//
//  PersonalizedPreparationComponents.swift
//  Sprouts
//
//  Created by user@17 on 26/10/26.
//
import SwiftUI

struct PersonalizedPreparationHeader: View {
    let darkGreen: Color
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(SproutsFont.display(size: 18, weight: .semibold))
                    .foregroundStyle(darkGreen)
                    .frame(width: 44, height: 44)
                    .background(.white)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Go back")

            Text("Let's prepare your blend.")
                .font(SproutsFont.display(size: 28, weight: .bold))
                .tracking(-0.7)
                .foregroundStyle(darkGreen)
                .fixedSize(horizontal: false, vertical: true)
                .minimumScaleFactor(0.8)

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct PersonalizedPreparationStepCard: View {
    let step: PreparationStep
    let stepNumber: Int
    let totalSteps: Int
    let isCompleted: Bool
    let lime: Color
    let green: Color
    let darkGreen: Color
    let mutedGreen: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("STEP \(stepNumber) OF \(totalSteps)")
                    .font(SproutsFont.display(size: 12, weight: .bold))
                    .tracking(1)
                    .foregroundStyle(green)

                Spacer()

                Image(systemName: step.icon)
                    .font(SproutsFont.display(size: 22))
                    .foregroundStyle(green)
                    .frame(width: 48, height: 48)
                    .background(lime.opacity(0.7))
                    .clipShape(Circle())
            }

            Text(step.title)
                .font(SproutsFont.display(size: 24, weight: .bold))
                .foregroundStyle(darkGreen)

            Text(step.detail)
                .font(SproutsFont.display(size: 15))
                .foregroundStyle(mutedGreen)
                .lineSpacing(5)

            if isCompleted {
                Label(
                    "Step completed",
                    systemImage: "checkmark.circle.fill"
                )
                .font(SproutsFont.display(size: 14, weight: .semibold))
                .foregroundStyle(green)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(22)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 26))
    }
}

struct PersonalizedPreparationNotesCard: View {
    @Binding var notes: String
    let lime: Color
    let darkGreen: Color
    let mutedGreen: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Preparation Notes")
                .font(SproutsFont.display(size: 18, weight: .bold))
                .foregroundStyle(darkGreen)

            Text("Record what you did or anything to remember.")
                .font(SproutsFont.display(size: 13))
                .foregroundStyle(mutedGreen)

            TextEditor(text: $notes)
                .font(SproutsFont.display(size: 14))
                .frame(minHeight: 100)
                .scrollContentBackground(.hidden)
                .padding(8)
                .background(lime.opacity(0.35))
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .padding(20)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }
}

struct PersonalizedPreparationActionButtons: View {
    let allStepsCompleted: Bool
    let darkGreen: Color
    let green: Color
    let onMarkComplete: () -> Void
    let onSaveAndLeave: () -> Void

    var body: some View {
        VStack(spacing: 8) {
            Button(action: onSaveAndLeave) {
                Text("Save & Leave")
                    .font(SproutsFont.display(size: 15, weight: .semibold))
                    .foregroundStyle(darkGreen.opacity(0.72))
                    .frame(maxWidth: .infinity, minHeight: 36)
            }
            .buttonStyle(.plain)

            Button(action: onMarkComplete) {
                Text(
                    allStepsCompleted
                        ? "Finish Preparation"
                        : "Mark as Complete"
                )
                .font(SproutsFont.display(size: 16, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 58)
                .background(green, in: Capsule())
                .shadow(color: green.opacity(0.18), radius: 8, y: 4)
            }
            .buttonStyle(.plain)
        }
    }
}
