import SwiftUI

struct RecoveryStepDemoView: View {
    var track: RecoveryTrack
    var task: RecoveryTask
    var stepIndex: Int
    var onClose: () -> Void
    var onMarkDone: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var model: StepViewModel
    @State private var pulse = false

    init(
        track: RecoveryTrack,
        task: RecoveryTask,
        stepIndex: Int,
        onClose: @escaping () -> Void,
        onMarkDone: @escaping () -> Void
    ) {
        self.track = track
        self.task = task
        self.stepIndex = stepIndex
        self.onClose = onClose
        self.onMarkDone = onMarkDone
        _model = State(initialValue: StepViewModel(
            dos: RecoveryCopy.substeps(for: task).prefix(3).map(\.title),
            donts: RecoveryCopy.donts(for: task),
            isDone: task.isDone
        ))
    }

    private var stepCount: Int { max(track.todaysTasks.count, 1) }
    private var isActive: Bool { model.allChecked || task.isDone }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            ProgressSegments(count: stepCount, filled: Double(stepIndex) + model.progress)
                .padding(.horizontal, 20)
                .padding(.top, 12)
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    hero.staggerIn(0, shown: model.hasAppeared)
                    titleBlock.staggerIn(1, shown: model.hasAppeared)
                    doSection.staggerIn(2, shown: model.hasAppeared)
                    avoidSection.staggerIn(3, shown: model.hasAppeared)
                    whyCard.staggerIn(4, shown: model.hasAppeared)
                }
                .padding(20)
            }
            .scrollIndicators(.hidden)
            bottomBar.staggerIn(5, shown: model.hasAppeared)
        }
        .background(RecoveryPalette.background.ignoresSafeArea())
        .onAppear {
            model.hasAppeared = true
            if reduceMotion == false {
                withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) { pulse = true }
            }
        }
        .task(id: model.hasAppeared) {
            guard model.hasAppeared, reduceMotion == false else { return }
            try? await Task.sleep(for: .seconds(Motion.shakeDelay))
            model.shakeReady = true
        }
        .task(id: model.isFinishing) {
            guard model.isFinishing else { return }
            try? await Task.sleep(for: .seconds(Motion.advanceDelay))
            onMarkDone()
        }
    }

    private var topBar: some View {
        HStack {
            PlantPotBackButton(action: onClose)
            Spacer()
            Text("Step \(stepIndex + 1) of \(stepCount) · Day \(track.day)")
                .font(.system(.footnote, design: .rounded, weight: .semibold))
                .foregroundStyle(RecoveryPalette.primary)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Capsule().fill(RecoveryPalette.primaryLight))
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    private var hero: some View {
        let kind = RecoveryCopy.demoKind(for: task)
        return Group {
            if kind == .remove || kind == .wipe {
                LeafHeroView(tool: kind == .wipe ? .cloth : .scissors, allClean: model.allChecked)
            } else {
                RecoveryDemoArt(kind: kind, pulsing: pulse)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 190)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(LinearGradient(
                    colors: [RecoveryPalette.primaryLight, RecoveryPalette.primaryLight.opacity(0.6)],
                    startPoint: .top,
                    endPoint: .bottom
                ))
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(task.title)
                .font(.system(.title, design: .rounded, weight: .bold))
                .foregroundStyle(RecoveryPalette.text)
                .accessibilityAddTraits(.isHeader)
            if task.detail.isEmpty == false {
                Text(task.detail)
                    .font(.system(.body, design: .rounded))
                    .foregroundStyle(RecoveryPalette.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var doSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionLabel("Do · tick as you go", color: RecoveryPalette.secondary)
            Text("Work through these in order. Tick each one when it’s done, then tap the button below.")
                .font(.system(.footnote, design: .rounded))
                .foregroundStyle(RecoveryPalette.secondary)
                .padding(.horizontal, 4)
            card {
                ForEach(Array(model.dos.enumerated()), id: \.offset) { index, item in
                    if index > 0 { divider }
                    CheckRow(title: item, isChecked: model.isChecked(index)) {
                        withAnimation(Motion.progress) { model.toggle(index) }
                    }
                }
            }
        }
    }

    private var avoidSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionLabel("Avoid", color: RecoveryPalette.danger)
            card {
                ForEach(Array(model.donts.enumerated()), id: \.offset) { index, item in
                    if index > 0 { divider }
                    AvoidRow(text: item, shakeTrigger: model.shakeReady)
                }
            }
        }
    }

    private var whyCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Why this helps", systemImage: "lightbulb")
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                .foregroundStyle(RecoveryPalette.primary)
            Text(RecoveryCopy.why(for: task))
                .font(.system(.footnote, design: .rounded))
                .foregroundStyle(RecoveryPalette.text)
            if task.when.isEmpty == false {
                Text("When: \(task.when)")
                    .font(.system(.footnote, design: .rounded))
                    .foregroundStyle(RecoveryPalette.secondary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(RecoveryPalette.primaryLight))
        .accessibilityElement(children: .combine)
    }

    private var bottomBar: some View {
        VStack(spacing: 0) {
            RecoveryPalette.divider.frame(height: 1)
            Button { model.finish() } label: { buttonLabel }
                .buttonStyle(PrimaryButtonStyle(isActive: isActive))
                .disabled(task.isDone || model.isFinishing)
                .phaseAnimator(
                    model.allChecked && reduceMotion == false ? [1.0, Motion.pulseScale, 1.0] : [1.0],
                    trigger: model.allChecked
                ) { content, scale in
                    content.scaleEffect(scale)
                } animation: { _ in
                    Motion.press
                }
                .sensoryFeedback(.success, trigger: model.isFinishing)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
        }
        .background(RecoveryPalette.background.ignoresSafeArea(edges: .bottom))
    }

    private var buttonLabel: some View {
        ZStack {
            Label(finishTitle, systemImage: "checkmark")
                .opacity(model.isFinishing ? 0 : 1)
            CheckmarkShape()
                .trim(from: 0, to: model.isFinishing ? 1 : 0)
                .stroke(Color.white, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                .frame(width: 28, height: 28)
        }
        .animation(reduceMotion ? Motion.reducedFade : Motion.tick, value: model.isFinishing)
    }

    private var finishTitle: String {
        if task.isDone {
            return "Done"
        }
        return stepIndex >= stepCount - 1 ? "Finish today" : "Done, next step"
    }

    private var divider: some View {
        RecoveryPalette.divider
            .frame(height: 1)
            .padding(.leading, 42)
    }

    private func sectionLabel(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.system(.footnote, design: .rounded, weight: .medium))
            .textCase(.uppercase)
            .tracking(0.8)
            .foregroundStyle(color)
            .padding(.leading, 4)
            .accessibilityAddTraits(.isHeader)
    }

    private func card<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 0, content: content)
            .padding(.leading, 16)
            .padding(.trailing, 16)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(RecoveryPalette.card))
    }
}

// MARK: - Previews
#Preview("Recovery step demo") {
    RecoveryStepDemoView(
        track: .preview,
        task: RecoveryTrack.preview.tasks[0],
        stepIndex: 0,
        onClose: {},
        onMarkDone: {}
    )
}
