import SwiftUI

struct RecoveryTrackHero: View {
    @Environment(\.colorScheme) private var scheme
    var track: RecoveryTrack

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Day \(track.day) of \(track.totalDays)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.muted(scheme))
                    Text(track.plantName)
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(Theme.ink(scheme))
                    levelChip
                }
                Spacer(minLength: 8)
                RecoveryRing(done: track.todayDoneCount, total: max(track.todaysTasks.count, 1))
                    .frame(width: 78, height: 78)
            }
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Whole plan")
                        .font(.caption)
                        .foregroundStyle(Theme.muted(scheme))
                    Spacer()
                    Text("\(track.planPercent)%")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.muted(scheme))
                }
                ProgressView(value: Double(track.planPercent), total: 100)
                    .tint(Theme.primary)
            }
        }
        .padding(18)
        .background(Theme.card(scheme), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private var levelChip: some View {
        let worse = track.lastCondition == .worse
        return HStack(spacing: 6) {
            Circle()
                .fill(worse ? Color.red : Theme.warningInk)
                .frame(width: 8, height: 8)
            Text(track.statusLabel)
                .font(.caption.weight(.bold))
                .foregroundStyle(worse ? Color.red : Theme.warningInk)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            (worse ? Color.red.opacity(0.12) : Theme.warning),
            in: Capsule()
        )
    }
}

struct RecoveryRing: View {
    @Environment(\.colorScheme) private var scheme
    var done: Int
    var total: Int

    var body: some View {
        let fraction = total == 0 ? 0 : CGFloat(done) / CGFloat(total)
        return ZStack {
            Circle().stroke(Theme.chip, lineWidth: 9)
            Circle()
                .trim(from: 0, to: fraction)
                .stroke(Theme.primary, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 0) {
                Text("\(done)")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Theme.ink(scheme))
                Text("of \(total)")
                    .font(.caption2)
                    .foregroundStyle(Theme.muted(scheme))
            }
        }
    }
}

struct RecoveryDayRail: View {
    @Environment(\.colorScheme) private var scheme
    var track: RecoveryTrack

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(1...track.totalDays, id: \.self) { day in
                    dayPill(day)
                }
            }
        }
        .accessibilityElement(children: .contain)
    }

    private func dayPill(_ day: Int) -> some View {
        let current = day == track.day
        let complete = day < track.day
        return ZStack {
            Circle()
                .fill(complete ? Theme.primary : Theme.card(scheme))
                .frame(width: 44, height: 44)
            Circle()
                .stroke(stroke(current: current, complete: complete), lineWidth: current ? 2.4 : 1.4)
                .frame(width: 44, height: 44)
            if complete {
                Image(systemName: "checkmark")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(Color.white)
            } else {
                Text("\(day)")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(current ? Theme.primary : Theme.muted(scheme))
            }
        }
        .accessibilityLabel(complete ? "Day \(day) complete" : "Day \(day)")
        .accessibilityAddTraits(current ? .isSelected : [])
    }

    private func stroke(current: Bool, complete: Bool) -> Color {
        if complete {
            return Theme.primary
        }
        return current ? Theme.primary : Theme.primary.opacity(0.28)
    }
}

struct RecoveryProtocolList: View {
    @Environment(\.colorScheme) private var scheme
    var track: RecoveryTrack
    var onSelect: (RecoveryTask) -> Void
    var onUpdateCondition: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Today's care")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Theme.ink(scheme))
                Spacer()
                Button("Update condition", action: onUpdateCondition)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.primary)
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
            .background(Theme.card(scheme), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
    }

    private func isNext(_ task: RecoveryTask) -> Bool {
        task.id == track.firstIncompleteToday?.id
    }

    private func protocolRow(_ task: RecoveryTask, isNext: Bool) -> some View {
        HStack(spacing: 12) {
            Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                .font(.title3)
                .foregroundStyle(task.isDone ? Theme.primary : Theme.muted(scheme).opacity(0.7))
            Text(task.title)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.ink(scheme))
                .strikethrough(task.isDone)
                .multilineTextAlignment(.leading)
            Spacer(minLength: 8)
            if isNext {
                Text("Next")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Theme.primary, in: Capsule())
            }
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.muted(scheme))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 16)
        .contentShape(Rectangle())
        .accessibilityLabel(task.title)
        .accessibilityHint(isNext ? "Next task" : "Open task")
    }
}
