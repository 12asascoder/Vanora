import SwiftUI

struct RecoveryStepDemoView: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var track: RecoveryTrack
    var task: RecoveryTask
    var stepIndex: Int
    var onClose: () -> Void
    var onMarkDone: () -> Void
    var onFinishDay: () -> Void

    @State private var burst = false

    private var lastStep: Bool {
        track.todayComplete
            || (track.todayDoneCount + (task.isDone ? 0 : 1) >= track.todaysTasks.count
                && task.isDone == false)
    }

    private var showFinish: Bool {
        track.todayComplete
    }

    var body: some View {
        SproutScreen {
            VStack(alignment: .leading, spacing: 16) {
                header
                progressTicks
                Text(task.title)
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(Theme.ink(scheme))
                    .fixedSize(horizontal: false, vertical: true)
                demoCard
                substeps
                Spacer(minLength: 8)
                if showFinish {
                    Button(action: finish) {
                        Label("Finish Day \(track.day)", systemImage: "leaf.fill")
                    }
                    .buttonStyle(SproutButtonStyle())
                } else {
                    Button(action: mark) {
                        Label("Mark step done", systemImage: "checkmark")
                    }
                    .buttonStyle(SproutButtonStyle())
                }
            }
            .padding(.horizontal, Theme.pad)
            .padding(.top, 10)
            .padding(.bottom, 16)
        }
        .onAppear {
            if showFinish && reduceMotion == false {
                withAnimation(.spring(duration: 0.7)) { burst = true }
            }
        }
    }

    private var header: some View {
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
            Text("Step \(stepIndex + 1) of \(track.todaysTasks.count)")
                .font(.headline.weight(.bold))
                .foregroundStyle(Theme.ink(scheme))
            Spacer()
            Color.clear.frame(width: 40, height: 40)
        }
    }

    private var progressTicks: some View {
        HStack(spacing: 6) {
            ForEach(0..<track.todaysTasks.count, id: \.self) { index in
                Capsule()
                    .fill(index <= stepIndex ? Theme.primary : Theme.chip)
                    .frame(height: 6)
            }
        }
    }

    private var demoCard: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Theme.card(scheme))
            RecoveryDemoArt()
                .padding(.top, 28)
            Text("Live demo")
                .font(.caption.weight(.bold))
                .foregroundStyle(Theme.primary)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Theme.chip, in: Capsule())
                .padding(12)
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Image(systemName: "arrow.clockwise")
                        .foregroundStyle(Theme.muted(scheme))
                        .frame(width: 36, height: 36)
                        .background(Theme.card(scheme), in: Circle())
                        .padding(12)
                }
            }
        }
        .frame(height: 210)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: 8, y: 3)
    }

    private var substeps: some View {
        let items = RecoveryCopy.substeps(for: task)
        return VStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                HStack(spacing: 12) {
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
                        .font(.headline)
                        .foregroundStyle(Theme.ink(scheme))
                    Spacer()
                }
                .padding(12)
                .background(index == 0 ? Theme.chip.opacity(0.65) : Theme.card(scheme))
                if index < items.count - 1 {
                    Divider().padding(.leading, 52)
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func mark() {
        Haptics.success()
        onMarkDone()
        if lastStep && reduceMotion == false {
            withAnimation(.spring(duration: 0.7)) { burst = true }
        }
    }

    private func finish() {
        Haptics.success()
        onFinishDay()
    }
}

struct RecoveryDemoArt: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            Theme.canvas(.light).opacity(0.35)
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
