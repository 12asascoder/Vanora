import SwiftUI

struct RecoveryTrackView: View {
    @Environment(\.colorScheme) private var scheme
    var track: RecoveryTrack?
    var status: ScreenStatus
    var onUpdate: () -> Void
    var onRetry: () -> Void
    var onBack: () -> Void

    var body: some View {
        SproutScreen {
            VStack(spacing: 12) {
                SproutTopBar(title: "Recovery Track", backTitle: "Back", onBack: onBack)
                if status.isLoading {
                    ProgressView("Loading the plan")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let message = status.errorMessage, track == nil {
                    SproutStateMessage(
                        title: "Plan not available",
                        message: message,
                        retryTitle: "Try again",
                        onRetry: onRetry
                    )
                } else if let track {
                    bodyContent(track)
                } else {
                    SproutStateMessage(
                        title: "No recovery plan yet",
                        message: "Daily tasks show up here after a diagnosis is saved.",
                        retryTitle: nil,
                        onRetry: nil
                    )
                }
            }
            .padding(Theme.pad)
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private func bodyContent(_ track: RecoveryTrack) -> some View {
        VStack(spacing: 12) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header(track)
                    progress(track)
                    tasks(track)
                    photos(track)
                }
            }
            Button("Update Plant Condition", action: update)
                .buttonStyle(SproutButtonStyle())
        }
    }

    private func header(_ track: RecoveryTrack) -> some View {
        SproutCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Day \(track.day) of \(track.totalDays)")
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .foregroundStyle(Theme.ink(scheme))
                        .background(Theme.canvas(scheme), in: Capsule())
                    Spacer()
                    HStack(spacing: 6) {
                        Circle().fill(Theme.primary).frame(width: 8, height: 8)
                        Text("Moderate Recovery")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Theme.primary)
                    }
                }
                HStack {
                    Text(track.plantName)
                        .font(.title2.weight(.bold))
                        .foregroundStyle(Theme.ink(scheme))
                    Spacer()
                    Image(systemName: "leaf.fill")
                        .foregroundStyle(Theme.primary)
                        .frame(width: 44, height: 44)
                        .background(Theme.chip, in: Circle())
                }
                if track.issue.isEmpty == false {
                    Label("Diagnosis: \(track.issue)", systemImage: "drop")
                        .font(.subheadline)
                        .foregroundStyle(Theme.muted(scheme))
                }
            }
        }
    }

    private func progress(_ track: RecoveryTrack) -> some View {
        HStack {
            Label("Care Protocol", systemImage: "list.clipboard")
                .font(.headline)
                .foregroundStyle(Theme.ink(scheme))
            Spacer()
            Text("\(track.doneCount) of \(track.totalTasks) Completed")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Theme.muted(scheme))
        }
    }

    private func tasks(_ track: RecoveryTrack) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if track.tasks.isEmpty {
                Text("No care tasks yet.")
                    .foregroundStyle(Theme.muted(scheme))
            }
            ForEach(track.tasks) { task in
                taskRow(task)
            }
        }
    }

    private func taskRow(_ task: RecoveryTask) -> some View {
        let current = task.isDone == false && task.when.lowercased().contains("due")
        return HStack(alignment: .center, spacing: 10) {
            Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(current || task.isDone ? Theme.primary : Theme.muted(scheme))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .foregroundStyle(Theme.ink(scheme))
                if task.sourceName.isEmpty == false {
                    Text("Source: \(task.sourceName)")
                        .font(.caption2)
                        .foregroundStyle(Theme.muted(scheme))
                }
            }
            Spacer()
            if task.when.isEmpty == false {
                Text(task.when)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .foregroundStyle(current ? Theme.primary : Theme.muted(scheme))
                    .background(current ? Theme.chip : Color.clear, in: Capsule())
            }
        }
        .padding(12)
        .background(current ? Theme.chip.opacity(0.55) : Color.clear, in: RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .combine)
    }

    private func photos(_ track: RecoveryTrack) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("Photo Timeline", systemImage: "photo.on.rectangle")
                    .font(.headline)
                    .foregroundStyle(Theme.ink(scheme))
                Spacer()
                Text("Stage Comparison")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .foregroundStyle(Theme.muted(scheme))
                    .background(Theme.canvas(scheme), in: Capsule())
            }
            if track.photos.isEmpty {
                RoundedRectangle(cornerRadius: 18)
                    .stroke(style: StrokeStyle(lineWidth: 2, dash: [7, 5]))
                    .frame(height: 110)
                    .overlay {
                        VStack(spacing: 6) {
                            Image(systemName: "camera")
                            Text("No progress photos yet")
                        }
                        .foregroundStyle(Theme.muted(scheme))
                    }
            } else {
                ScrollView(.horizontal) {
                    HStack(spacing: 10) {
                        ForEach(track.photos) { photo in
                            photoCell(photo)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func photoCell(_ photo: ProgressPhoto) -> some View {
        VStack {
            if let data = photo.imageData, let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 120, height: 90)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            } else {
                RoundedRectangle(cornerRadius: 14)
                    .fill(Theme.chip)
                    .frame(width: 120, height: 90)
                    .overlay { Image(systemName: "leaf") }
            }
            Text(photo.dayLabel)
                .font(.caption)
                .foregroundStyle(Theme.muted(scheme))
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(photo.dayLabel)
    }

    private func update() {
        Haptics.tap()
        onUpdate()
    }
}

#if DEBUG
#Preview("Recovery empty") {
    RecoveryTrackView(track: nil, status: ScreenStatus(), onUpdate: {}, onRetry: {}, onBack: {})
}

#Preview("Recovery loading") {
    RecoveryTrackView(
        track: nil,
        status: ScreenStatus(isLoading: true),
        onUpdate: {},
        onRetry: {},
        onBack: {}
    )
}

#Preview("Recovery error") {
    RecoveryTrackView(
        track: nil,
        status: ScreenStatus(errorMessage: "The recovery plan could not be loaded."),
        onUpdate: {},
        onRetry: {},
        onBack: {}
    )
}
#endif
