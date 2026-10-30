//
//  Create BatchTimelineComponents.swift
//  Sprouts
//
//  Created by user@17 on 26/10/26.
//
import Foundation
import SwiftUI

// MARK: - Shared Colors

enum BatchTimelinePalette {
    static let lime = Color(red: 0.91, green: 0.95, blue: 0.61)
    static let green = Color(red: 0.12, green: 0.46, blue: 0.17)
    static let darkGreen = Color(red: 0.10, green: 0.20, blue: 0.12)
    static let lightGreen = Color(red: 0.90, green: 0.94, blue: 0.87)
    static let cardGray = Color(red: 0.97, green: 0.95, blue: 0.95)
}

// MARK: - Shared Font

enum SproutsFont {
    static func display(
        size: CGFloat,
        weight: Font.Weight = .regular
    ) -> Font {
        .system(size: size, weight: weight, design: .default)
    }
}

// MARK: - Summary Card

struct BatchSummaryCard: View {
    let batch: ActiveBatch
    let currentStepNumber: Int?
    let totalSteps: Int

    private var progress: Double {
        Double(batch.progress) / 100
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(batch.title)
                .font(SproutsFont.display(size: 25, weight: .bold))
                .foregroundStyle(BatchTimelinePalette.darkGreen)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 8) {
                infoPill(
                    currentStepNumber.map {
                        "Step \($0) of \(totalSteps)"
                    } ?? "All Steps Complete"
                )

                infoPill(
                    "\(batch.completedSteps.count) of \(totalSteps) complete"
                )
            }

            HStack {
                Text("Progress")
                    .font(SproutsFont.display(size: 16, weight: .medium))

                Spacer()

                Text("\(batch.progress)%")
                    .font(SproutsFont.display(size: 17, weight: .semibold))
                    .foregroundStyle(BatchTimelinePalette.green)
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(BatchTimelinePalette.lightGreen)

                    Capsule()
                        .fill(BatchTimelinePalette.green)
                        .frame(width: geometry.size.width * progress)
                }
            }
            .frame(height: 10)

            Text(batch.stage)
                .font(SproutsFont.display(size: 13, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .padding(22)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 27))
    }

    private func infoPill(_ title: String) -> some View {
        Text(title)
            .font(SproutsFont.display(size: 12, weight: .medium))
            .foregroundStyle(BatchTimelinePalette.green)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(BatchTimelinePalette.cardGray)
            .clipShape(Capsule())
    }
}

// MARK: - Ingredients Card

struct BatchIngredientsCard: View {
    let ingredients: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Ingredients")
                .font(SproutsFont.display(size: 19, weight: .semibold))
                .foregroundStyle(BatchTimelinePalette.darkGreen)

            if ingredients.isEmpty {
                Text("No ingredients recorded.")
                    .font(SproutsFont.display(size: 14))
                    .foregroundStyle(.secondary)
            } else {
                ForEach(
                    Array(ingredients.enumerated()),
                    id: \.offset
                ) { _, ingredient in
                    Label(ingredient, systemImage: "leaf")
                        .font(SproutsFont.display(size: 14))
                        .foregroundStyle(BatchTimelinePalette.green)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 25))
    }
}

// MARK: - Preparation Stages Card

struct BatchStagesCard: View {
    let totalSteps: Int
    let completedSteps: Set<Int>
    let currentStepNumber: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Preparation Steps")
                .font(SproutsFont.display(size: 19, weight: .semibold))
                .foregroundStyle(BatchTimelinePalette.darkGreen)

            ForEach(0..<max(totalSteps, 1), id: \.self) { index in
                stageRow(index: index)
            }
        }
        .padding(14)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 26))
    }

    private func stageRow(index: Int) -> some View {
        let isComplete = completedSteps.contains(index)
        let isCurrent = currentStepNumber == index + 1

        return HStack(alignment: .top, spacing: 12) {
            Image(
                systemName: isComplete
                    ? "checkmark.circle.fill"
                    : "circle"
            )
            .font(SproutsFont.display(size: 24))
            .foregroundStyle(
                isComplete ? BatchTimelinePalette.green : .gray
            )

            VStack(alignment: .leading, spacing: 5) {
                Text("Step \(index + 1)")
                    .font(SproutsFont.display(size: 15, weight: .semibold))
                    .foregroundStyle(BatchTimelinePalette.darkGreen)

                Text(
                    isComplete
                        ? "Completed"
                        : isCurrent ? "Current step" : "Upcoming"
                )
                .font(SproutsFont.display(size: 12))
                .foregroundStyle(
                    isCurrent ? BatchTimelinePalette.green : .secondary
                )
            }

            Spacer()

            if isCurrent && !isComplete {
                Text("NEXT")
                    .font(SproutsFont.display(size: 10, weight: .bold))
                    .foregroundStyle(BatchTimelinePalette.green)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(BatchTimelinePalette.lightGreen)
                    .clipShape(Capsule())
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(BatchTimelinePalette.cardGray)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}

// MARK: - Notes Card

struct BatchNotesCard: View {
    @Binding var notes: String
    let onSave: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Batch Notes")
                    .font(SproutsFont.display(size: 19, weight: .semibold))
                    .foregroundStyle(BatchTimelinePalette.darkGreen)

                Spacer()

                Image(systemName: "square.and.pencil")
                    .foregroundStyle(BatchTimelinePalette.green)
            }

            TextEditor(text: $notes)
                .font(SproutsFont.display(size: 14))
                .scrollContentBackground(.hidden)
                .frame(minHeight: 90)
                .padding(8)
                .background(BatchTimelinePalette.cardGray)
                .clipShape(RoundedRectangle(cornerRadius: 15))

            Button(action: onSave) {
                Label("Save Notes", systemImage: "square.and.arrow.down")
                    .font(SproutsFont.display(size: 14, weight: .medium))
                    .foregroundStyle(BatchTimelinePalette.green)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        BatchTimelinePalette.lightGreen.opacity(0.55)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 13))
            }
            .buttonStyle(.plain)
        }
        .padding(20)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 25))
    }
}
