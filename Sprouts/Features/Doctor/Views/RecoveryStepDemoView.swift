import SwiftUI

struct RecoveryStepDemoView: View {
    @Environment(\.colorScheme) private var scheme
    var track: RecoveryTrack
    var task: RecoveryTask
    var stepIndex: Int
    var onClose: () -> Void
    var onMarkDone: () -> Void
    var onSkip: () -> Void

    private var stepLabel: String {
        "Task \(stepIndex + 1) of \(track.todaysTasks.count)"
    }

    var body: some View {
        SproutPinnedChrome {
            SproutTopBar(title: stepLabel, backTitle: "Back", onBack: onClose)
        } content: {
            Text(task.title)
                .font(.largeTitle.weight(.bold))
                .foregroundStyle(Theme.ink(scheme))
                .fixedSize(horizontal: false, vertical: true)
            demoCard
            substeps
        } footer: {
            VStack(spacing: 10) {
                Button(task.isDone ? "Done" : "Mark done", action: onMarkDone)
                    .buttonStyle(SproutButtonStyle())
                    .disabled(task.isDone)
                    .opacity(task.isDone ? 0.55 : 1)
                Button("Skip for now", action: onSkip)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.muted(scheme))
                    .frame(maxWidth: .infinity, minHeight: 36)
            }
        }
    }

    private var demoCard: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Theme.chip.opacity(0.55))
            RecoveryDemoArt()
                .padding(.top, 28)
            Text("Live demo")
                .font(.caption.weight(.bold))
                .foregroundStyle(Theme.primary)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Theme.card(scheme), in: Capsule())
                .padding(12)
        }
        .frame(height: 210)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var substeps: some View {
        let items = RecoveryCopy.substeps(for: task)
        return VStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                HStack(alignment: .top, spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(index == 0 ? Theme.chip : Color.clear)
                            .frame(width: 28, height: 28)
                        Text("\(index + 1)")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(Theme.ink(scheme))
                    }
                    .overlay(Circle().stroke(Theme.primary.opacity(0.25), lineWidth: 1))
                    Text(item.title)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Theme.ink(scheme))
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .padding(12)
                .background(index == 0 ? Theme.chip.opacity(0.65) : Color.clear)
                if index < items.count - 1 {
                    Divider().padding(.leading, 52)
                }
            }
        }
        .background(Theme.card(scheme), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

struct RecoveryDemoArt: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.clear
            Rectangle()
                .fill(Color(red: 0.45, green: 0.32, blue: 0.18))
                .frame(height: 28)
            HStack(alignment: .bottom, spacing: 18) {
                stem
                stem.scaleEffect(0.85)
            }
            .padding(.bottom, 28)
        }
        .accessibilityHidden(true)
    }

    private var stem: some View {
        ZStack(alignment: .top) {
            Capsule()
                .fill(Theme.primary)
                .frame(width: 8, height: 110)
            VStack(spacing: -6) {
                leaf.rotationEffect(.degrees(-28))
                leaf.rotationEffect(.degrees(32))
            }
            .offset(y: 18)
            Circle()
                .fill(Color.red.opacity(0.85))
                .frame(width: 22, height: 22)
                .offset(x: 16, y: 70)
        }
    }

    private var leaf: some View {
        Capsule()
            .fill(Theme.cactus)
            .frame(width: 36, height: 16)
    }
}
