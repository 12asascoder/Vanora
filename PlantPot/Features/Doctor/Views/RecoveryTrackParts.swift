import SwiftUI

struct RecoveryTrackHero: View {
    var track: RecoveryTrack

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(eyebrow)
                .font(PlantPotChrome.caption(12))
                .foregroundColor(PlantPotChrome.forest)
                .textCase(.uppercase)
                .tracking(0.7)

            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(track.plantName.isEmpty ? "Your plant" : track.plantName)
                        .font(PlantPotChrome.title(28))
                        .foregroundColor(PlantPotChrome.ink)
                    levelChip
                }
                Spacer(minLength: 8)
                RecoveryRing(done: track.todayDoneCount, total: max(track.todaysTasks.count, 1))
                    .frame(width: 78, height: 78)
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Whole plan")
                        .font(PlantPotChrome.caption(12))
                        .foregroundColor(PlantPotChrome.muted)
                    Spacer()
                    Text("\(track.planPercent)%")
                        .font(PlantPotChrome.caption(12))
                        .foregroundColor(PlantPotChrome.muted)
                }
                ProgressView(value: Double(track.planPercent), total: 100)
                    .tint(PlantPotChrome.forest)
            }
        }
        .padding(18)
        .background(cardFill)
        .overlay(cardStroke)
    }

    private var eyebrow: String {
        let issue = track.issue.trimmingCharacters(in: .whitespacesAndNewlines)
        let days = "\(track.totalDays)-day plan"
        if issue.isEmpty {
            return days
        }
        return "\(issue) · \(days)"
    }

    private var levelChip: some View {
        let worse = track.lastCondition == .worse
        return HStack(spacing: 6) {
            Circle()
                .fill(worse ? PlantPotTheme.danger : PlantPotChrome.needsCare)
                .frame(width: 8, height: 8)
            Text(track.statusLabel)
                .font(PlantPotChrome.caption(11))
                .foregroundColor(worse ? PlantPotTheme.danger : PlantPotChrome.ink)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            Capsule().fill(
                worse
                    ? PlantPotTheme.danger.opacity(0.12)
                    : PlantPotChrome.needsCare.opacity(0.28)
            )
        )
    }

    private var cardFill: some View {
        RoundedRectangle(cornerRadius: 24, style: .continuous)
            .fill(PlantPotChrome.card.opacity(0.96))
    }

    private var cardStroke: some View {
        RoundedRectangle(cornerRadius: 24, style: .continuous)
            .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
    }
}

struct RecoveryRing: View {
    var done: Int
    var total: Int

    var body: some View {
        let fraction = total == 0 ? 0 : CGFloat(done) / CGFloat(total)
        return ZStack {
            Circle().stroke(PlantPotChrome.sage.opacity(0.35), lineWidth: 9)
            Circle()
                .trim(from: 0, to: fraction)
                .stroke(PlantPotChrome.forest, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 0) {
                Text("\(done)")
                    .font(PlantPotChrome.title(20))
                    .foregroundColor(PlantPotChrome.ink)
                Text("of \(total)")
                    .font(PlantPotChrome.caption(11))
                    .foregroundColor(PlantPotChrome.muted)
            }
        }
    }
}

struct RecoveryDayRail: View {
    var track: RecoveryTrack

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(1...track.totalDays, id: \.self) { day in
                    dayPill(day)
                }
            }
            .padding(.horizontal, 2)
            .padding(.vertical, 4)
        }
        .accessibilityElement(children: .contain)
    }

    private func dayPill(_ day: Int) -> some View {
        let current = day == track.day
        let complete = day < track.day
        return ZStack {
            Circle()
                .fill(complete ? PlantPotChrome.forest : PlantPotChrome.card)
                .frame(width: 44, height: 44)
            Circle()
                .stroke(stroke(current: current, complete: complete), lineWidth: current ? 2.4 : 1.4)
                .frame(width: 44, height: 44)
            if complete {
                Image(systemName: "checkmark")
                    .font(.footnote.weight(.bold))
                    .foregroundColor(.white)
            } else {
                Text("\(day)")
                    .font(PlantPotChrome.heading(15))
                    .foregroundColor(current ? PlantPotChrome.forest : PlantPotChrome.muted)
            }
        }
        .accessibilityLabel(complete ? "Day \(day) complete" : "Day \(day)")
        .accessibilityAddTraits(current ? .isSelected : [])
    }

    private func stroke(current: Bool, complete: Bool) -> Color {
        if complete {
            return PlantPotChrome.forest
        }
        return current ? PlantPotChrome.forest : PlantPotChrome.forest.opacity(0.28)
    }
}

struct RecoveryProtocolList: View {
    var track: RecoveryTrack
    var onSelect: (RecoveryTask) -> Void
    var onUpdateCondition: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            planOverview

            HStack {
                Text("Today’s care")
                    .font(PlantPotChrome.heading(18))
                    .foregroundColor(PlantPotChrome.ink)
                Spacer()
                Button("Update condition", action: onUpdateCondition)
                    .font(PlantPotChrome.heading(13))
                    .foregroundColor(PlantPotChrome.forest)
            }

            VStack(spacing: 0) {
                ForEach(Array(track.todaysTasks.enumerated()), id: \.element.id) { index, task in
                    if index > 0 {
                        Divider().padding(.leading, 52)
                    }
                    Button {
                        onSelect(task)
                    } label: {
                        protocolRow(task, isNext: isNext(task))
                    }
                    .buttonStyle(.plain)
                }
            }
            .background(cardFill)
            .overlay(cardStroke)
        }
    }

    private var planOverview: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("The plan")
                .font(PlantPotChrome.heading(18))
                .foregroundColor(PlantPotChrome.ink)
            ForEach(RecoveryCopy.planPhases(for: track)) { phase in
                HStack(alignment: .top, spacing: 12) {
                    Text("\(phase.id)")
                        .font(PlantPotChrome.heading(14))
                        .foregroundColor(phase.isCurrent ? .white : PlantPotChrome.forest)
                        .frame(width: 32, height: 32)
                        .background(
                            Circle().fill(
                                phase.isCurrent
                                    ? PlantPotChrome.forest
                                    : PlantPotChrome.sage.opacity(0.4)
                            )
                        )
                    VStack(alignment: .leading, spacing: 3) {
                        Text("\(phase.dayLabel) / \(phase.title)")
                            .font(PlantPotChrome.heading(14))
                            .foregroundColor(PlantPotChrome.ink)
                        Text(phase.detail)
                            .font(PlantPotChrome.body(13))
                            .foregroundColor(PlantPotChrome.muted)
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardFill)
        .overlay(cardStroke)
    }

    private func isNext(_ task: RecoveryTask) -> Bool {
        task.id == track.firstIncompleteToday?.id
    }

    private func protocolRow(_ task: RecoveryTask, isNext: Bool) -> some View {
        HStack(spacing: 12) {
            Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                .font(.title3)
                .foregroundColor(task.isDone ? PlantPotChrome.forest : PlantPotChrome.muted.opacity(0.7))
            Text(task.title)
                .font(PlantPotChrome.heading(15))
                .foregroundColor(PlantPotChrome.ink)
                .strikethrough(task.isDone)
                .multilineTextAlignment(.leading)
            Spacer(minLength: 8)
            if isNext {
                Text("Next")
                    .font(PlantPotChrome.caption(11))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(PlantPotChrome.forest))
            }
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundColor(PlantPotChrome.muted)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 16)
        .contentShape(Rectangle())
        .accessibilityLabel(task.title)
        .accessibilityHint(isNext ? "Next task" : "Open task")
    }

    private var cardFill: some View {
        RoundedRectangle(cornerRadius: 22, style: .continuous)
            .fill(PlantPotChrome.card.opacity(0.96))
    }

    private var cardStroke: some View {
        RoundedRectangle(cornerRadius: 22, style: .continuous)
            .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
    }
}

// MARK: - Previews
#Preview("Recovery track parts") {
    ScrollView {
        VStack(spacing: 16) {
            RecoveryTrackHero(track: .preview)
            RecoveryRing(done: 1, total: 3)
            RecoveryDayRail(track: .preview)
            RecoveryProtocolList(track: .preview, onSelect: { _ in }, onUpdateCondition: {})
        }
        .padding()
    }
    .background(PlantPotChrome.cream)
}
