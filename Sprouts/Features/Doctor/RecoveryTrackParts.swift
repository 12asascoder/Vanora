import SwiftUI

struct RecoveryTrackHero: View {
    @Environment(\.colorScheme) private var scheme
    var track: RecoveryTrack

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Day \(track.day) of \(track.totalDays)")
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Theme.canvas(scheme), in: Capsule())
                    Text(track.plantName)
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(Theme.ink(scheme))
                    levelChip
                }
                Spacer(minLength: 8)
                RecoveryRing(done: track.todayDoneCount, total: max(track.todaysTasks.count, 1))
                    .frame(width: 86, height: 86)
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
                Label("\(track.experiencePoints) XP", systemImage: "bolt.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.primary)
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
    }

    private func dayPill(_ day: Int) -> some View {
        let current = day == track.day
        let locked = day > track.unlockedDay
        return ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(current ? Theme.primary : Theme.card(scheme))
                .frame(width: 52, height: 52)
            if locked {
                Image(systemName: "lock.fill")
                    .foregroundStyle(Theme.muted(scheme))
            } else if current {
                VStack(spacing: 2) {
                    Text("\(day)")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(Color.white)
                    Image(systemName: "leaf.fill")
                        .font(.caption2)
                        .foregroundStyle(Theme.chip)
                }
            } else {
                Text("\(day)")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(Theme.ink(scheme))
            }
        }
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(current ? Color.clear : Theme.chip, lineWidth: 1)
        }
        .accessibilityLabel(locked ? "Day \(day) locked" : "Day \(day)")
    }
}

struct RecoveryProtocolList: View {
    @Environment(\.colorScheme) private var scheme
    var track: RecoveryTrack

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Care Protocol", systemImage: "line.3.horizontal.decrease")
                    .font(.headline)
                    .foregroundStyle(Theme.ink(scheme))
                Spacer()
                Text("\(track.todayDoneCount) of \(track.todaysTasks.count) done")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.muted(scheme))
            }
            ForEach(track.todaysTasks) { task in
                protocolRow(task)
            }
        }
    }

    private func protocolRow(_ task: RecoveryTask) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                .font(.title3)
                .foregroundStyle(task.isDone ? Theme.primary : Theme.muted(scheme))
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.headline)
                    .foregroundStyle(Theme.ink(scheme))
                    .strikethrough(task.isDone)
                if task.sourceName.isEmpty == false {
                    Label(task.sourceName, systemImage: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(Theme.primary)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(
            (task.isDone ? Theme.chip.opacity(0.55) : Theme.card(scheme)),
            in: RoundedRectangle(cornerRadius: 18, style: .continuous)
        )
    }
}
