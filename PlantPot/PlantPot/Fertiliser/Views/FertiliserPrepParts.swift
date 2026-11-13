import SwiftUI

// MARK: - Step tracker

/// Every step of the recipe in one row. Finished steps show a tick and can be tapped to review.
struct PrepStepTracker: View {
    let steps: [RecipeStep]
    /// Index of the step being worked on.
    let current: Int
    /// Index of the step on screen.
    let viewed: Int
    let onSelect: (Int) -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(Array(steps.enumerated()), id: \.element.id) { index, step in
                node(index: index, step: step)
                    .frame(maxWidth: .infinity)
            }
        }
        .background(alignment: .top) {
            track
        }
    }

    private var track: some View {
        GeometryReader { proxy in
            let slot = proxy.size.width / CGFloat(max(steps.count, 1))
            let filled = slot * CGFloat(min(current, steps.count - 1))
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(GardenPalette.wood.opacity(0.25))
                    .frame(width: max(0, proxy.size.width - slot), height: 3)
                Capsule()
                    .fill(GardenPalette.forest)
                    .frame(width: max(0, filled), height: 3)
            }
            .padding(.leading, slot / 2)
            .padding(.top, 14.5)
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.85), value: current)
    }

    private func node(index: Int, step: RecipeStep) -> some View {
        let isDone = index < current
        let isCurrent = index == current
        let isViewed = index == viewed
        return Button {
            onSelect(index)
        } label: {
            VStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill(nodeFill(isDone: isDone, isCurrent: isCurrent))
                    Circle()
                        .strokeBorder(
                            isCurrent ? GardenPalette.forest : GardenPalette.wood.opacity(0.4),
                            lineWidth: isDone ? 0 : (isCurrent ? 2.5 : 2)
                        )
                    if isDone {
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .heavy))
                            .foregroundStyle(GardenPalette.surface)
                    } else {
                        Text("\(index + 1)")
                            .font(.system(size: 13, weight: .heavy))
                            .foregroundStyle(isCurrent ? GardenPalette.forest : GardenPalette.inkTertiary)
                    }
                }
                .frame(width: 32, height: 32)
                .background(
                    Circle()
                        .fill(GardenPalette.forest.opacity(isViewed ? 0.22 : 0))
                        .padding(-4)
                )
                Text(step.shortTitle)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(labelColor(isViewed: isViewed, isReached: index <= current))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
        }
        .buttonStyle(.plain)
        .disabled(index > current)
        .accessibilityLabel("Step \(index + 1), \(step.title)")
        .accessibilityValue(isDone ? "Done" : (isCurrent ? "Current step" : "Not started"))
        .accessibilityAddTraits(isViewed ? .isSelected : [])
    }

    private func nodeFill(isDone: Bool, isCurrent: Bool) -> Color {
        if isDone {
            return GardenPalette.forest
        }
        return isCurrent ? GardenPalette.surface : GardenPalette.canvas
    }

    private func labelColor(isViewed: Bool, isReached: Bool) -> Color {
        if isViewed {
            return GardenPalette.forest
        }
        return isReached ? GardenPalette.ink : GardenPalette.inkTertiary
    }
}

// MARK: - Step detail

/// One step: what to do, what not to do, and why.
struct PrepStepDetail: View {
    let step: RecipeStep
    let number: Int
    let total: Int
    /// "Done today, 9:20 am" when looking back at a finished step.
    let finishedNote: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Step \(number) of \(total) · \(step.duration)")
                    .gardenEyebrow()
                Text(step.title)
                    .font(GardenFont.rounded(22))
                    .foregroundStyle(GardenPalette.ink)
                    .accessibilityAddTraits(.isHeader)
            }
            if let finishedNote {
                Label(finishedNote, systemImage: "checkmark")
                    .font(.system(size: 15))
                    .foregroundStyle(GardenPalette.okInk)
            } else if let wait = step.wait {
                PrepWaitCard(wait: wait)
            }
            PrepRuleList(
                title: "Do",
                items: step.dos,
                symbol: "checkmark",
                fill: GardenPalette.okSoft,
                ink: GardenPalette.okInk
            )
            PrepRuleList(
                title: "Don’t",
                items: step.donts,
                symbol: "xmark",
                fill: GardenPalette.critSoft,
                ink: GardenPalette.critInk
            )
            Text("\(Text("Why: ").bold())\(step.why)")
                .font(.system(size: 13))
                .foregroundStyle(GardenPalette.inkSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// A green "Do" or red "Don't" card.
struct PrepRuleList: View {
    let title: String
    let items: [String]
    let symbol: String
    let fill: Color
    let ink: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(ink)
            ForEach(items, id: \.self) { item in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Image(systemName: symbol)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(ink)
                    Text(item)
                        .font(.system(size: 15))
                        .foregroundStyle(GardenPalette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(fill))
        .accessibilityElement(children: .combine)
    }
}

/// Countdown card for steps that take time.
struct PrepWaitCard: View {
    let wait: RecipeWait

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.7))
                Circle()
                    .trim(from: 0, to: max(0.001, wait.progress))
                    .stroke(GardenPalette.water, lineWidth: 5)
                    .rotationEffect(.degrees(-90))
                    .padding(2.5)
                Circle()
                    .fill(Color(gardenHex: 0xF4F9FB))
                    .padding(5)
                Image(systemName: "clock")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(GardenPalette.water)
            }
            .frame(width: 48, height: 48)
            VStack(alignment: .leading, spacing: 2) {
                Text(wait.remaining)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(GardenPalette.waterInk)
                Text("We’ll remind you")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(GardenPalette.water)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(GardenPalette.waterSoft))
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Previews
#Preview("Fertiliser prep parts") {
    let recipe = FertiliserRecipe.kitchenCompost
    return ScrollView {
        VStack(spacing: 16) {
            PrepStepTracker(steps: recipe.steps, current: 1, viewed: 1, onSelect: { _ in })
            PrepStepDetail(step: recipe.steps[0], number: 1, total: recipe.steps.count, finishedNote: nil)
            PrepRuleList(
                title: "Do",
                items: recipe.steps[0].dos,
                symbol: "checkmark.circle.fill",
                fill: GardenPalette.okSoft,
                ink: GardenPalette.okInk
            )
            PrepWaitCard(
                wait: recipe.steps.first(where: { $0.wait != nil })?.wait
                    ?? RecipeWait(remaining: "3 days", progress: 0.4)
            )
        }
        .padding()
    }
    .background(GardenPalette.canvas)
}
