import SwiftUI

struct RecoveryDaySheet: View {
    @Environment(\.colorScheme) private var scheme
    var track: RecoveryTrack
    var onClose: () -> Void
    var onStart: () -> Void

    private var unfinished: Bool {
        track.todayDoneCount > 0 && track.todayComplete == false
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Theme.ink(scheme))
                        .frame(width: 40, height: 40)
                        .background(Theme.card(scheme), in: Circle())
                }
                .accessibilityLabel("Close")
                Spacer()
                Text("Day \(track.day)")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(Theme.ink(scheme))
                Spacer()
                Color.clear.frame(width: 40, height: 40)
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)

            VStack(alignment: .leading, spacing: 8) {
                Text(RecoveryCopy.overlayTitle(day: track.day, unfinished: unfinished))
                    .font(.title.weight(.bold))
                    .foregroundStyle(Theme.ink(scheme))
                Text(RecoveryCopy.overlayDetail(plant: track.plantName, count: track.todaysTasks.count))
                    .font(.subheadline)
                    .foregroundStyle(Theme.muted(scheme))
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            .padding(.bottom, 16)

            stepList
                .padding(.horizontal, 20)

            Spacer(minLength: 12)

            Button(action: onStart) {
                Label(unfinished ? "Continue Day \(track.day)" : "Start Day \(track.day)", systemImage: "leaf.fill")
            }
            .buttonStyle(SproutButtonStyle())
            .padding(.horizontal, 20)
            Text("+5 XP per step, +20 XP for finishing the day")
                .font(.caption)
                .foregroundStyle(Theme.muted(scheme))
                .frame(maxWidth: .infinity)
                .padding(.top, 8)
                .padding(.bottom, 18)
        }
        .background(Theme.canvas(scheme).ignoresSafeArea())
    }

    private var stepList: some View {
        let firstOpen = track.todaysTasks.firstIndex { $0.isDone == false }
        return VStack(spacing: 0) {
            ForEach(Array(track.todaysTasks.enumerated()), id: \.element.id) { index, task in
                HStack(alignment: .top, spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(task.isDone || index == firstOpen ? Theme.primary : Color.clear)
                            .frame(width: 32, height: 32)
                        if task.isDone {
                            Image(systemName: "checkmark")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(Color.white)
                        } else {
                            Text("\(index + 1)")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(index == firstOpen ? Color.white : Theme.ink(scheme))
                        }
                    }
                    .overlay(Circle().stroke(Theme.primary.opacity(0.35), lineWidth: 1.5))
                    VStack(alignment: .leading, spacing: 6) {
                        Text(task.title)
                            .font(.headline)
                            .foregroundStyle(Theme.ink(scheme))
                        if index == firstOpen && task.isDone == false {
                            Text("Start here")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(Color.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Theme.primary, in: Capsule())
                        }
                    }
                    Spacer(minLength: 0)
                }
                .padding(14)
                .background(index == firstOpen ? Theme.chip.opacity(0.7) : Theme.card(scheme))
                if index < track.todaysTasks.count - 1 {
                    Divider().padding(.leading, 58)
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Theme.chip, lineWidth: 1)
        }
    }
}
