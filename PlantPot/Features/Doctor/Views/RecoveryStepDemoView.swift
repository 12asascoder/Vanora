import SwiftUI

struct RecoveryStepDemoView: View {
    var track: RecoveryTrack
    var task: RecoveryTask
    var stepIndex: Int
    var onClose: () -> Void
    var onMarkDone: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false
    @State private var pulse = false

    private var stepCount: Int { max(track.todaysTasks.count, 1) }

    private var dos: [String] {
        RecoveryCopy.substeps(for: task).prefix(3).map(\.title)
    }

    private var donts: [String] {
        RecoveryCopy.donts(for: task)
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                PlantPotBackButton(action: onClose)
                Spacer()
                Text("Step \(stepIndex + 1) of \(stepCount) · Day \(track.day)")
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(PlantPotChrome.ink)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(Capsule().fill(PlantPotChrome.sage.opacity(0.4)))
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)

            stepProgress
                .padding(.horizontal, 20)
                .padding(.top, 12)

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    RecoveryDemoArt(kind: RecoveryCopy.demoKind(for: task), pulsing: pulse)
                        .frame(height: 160)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .fill(PlantPotChrome.sage.opacity(0.35))
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 12)

                    Text(task.title)
                        .font(PlantPotChrome.title(26))
                        .foregroundColor(PlantPotChrome.ink)
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 8)

                    doDontCard(isDo: true, items: Array(dos))
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 10)

                    doDontCard(isDo: false, items: donts)
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 10)

                    Text("Why: \(RecoveryCopy.why(for: task))")
                        .font(PlantPotChrome.body(13))
                        .foregroundColor(PlantPotChrome.muted)
                        .opacity(appeared ? 1 : 0)
                }
                .padding(20)
                .padding(.bottom, 120)
            }

            Button {
                Haptics.success()
                withAnimation(.spring(response: 0.4, dampingFraction: 0.82)) {
                    onMarkDone()
                }
            } label: {
                Label(finishTitle, systemImage: "checkmark")
                    .font(PlantPotChrome.heading(15))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        Capsule().fill(
                            task.isDone
                                ? PlantPotChrome.forest.opacity(0.45)
                                : PlantPotChrome.forest
                        )
                    )
            }
            .buttonStyle(.plain)
            .disabled(task.isDone)
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
            .background(PlantPotChrome.cream.ignoresSafeArea(edges: .bottom))
            .sensoryFeedback(.success, trigger: task.isDone)
        }
        .background(PlantPotChrome.cream.ignoresSafeArea())
        .onAppear(perform: playEntrance)
        .onChange(of: task.id) { _, _ in
            playEntrance()
        }
    }

    private var finishTitle: String {
        if task.isDone {
            return "Done"
        }
        if stepIndex >= stepCount - 1 {
            return "Finish today"
        }
        return "Done, next step"
    }

    private var stepProgress: some View {
        HStack(spacing: 6) {
            ForEach(0..<stepCount, id: \.self) { index in
                Capsule()
                    .fill(
                        index <= stepIndex
                            ? PlantPotChrome.forest
                            : PlantPotChrome.sage.opacity(0.35)
                    )
                    .frame(height: 5)
                    .animation(.spring(response: 0.45, dampingFraction: 0.85), value: stepIndex)
            }
        }
    }

    private func doDontCard(isDo: Bool, items: [String]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(isDo ? "Do" : "Don’t")
                .font(PlantPotChrome.heading(15))
                .foregroundColor(isDo ? PlantPotChrome.forest : PlantPotTheme.danger)
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: isDo ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundColor(isDo ? PlantPotChrome.forest : PlantPotTheme.danger)
                        .symbolEffect(.bounce, value: appeared && reduceMotion == false)
                    Text(item)
                        .font(PlantPotChrome.body(14))
                        .foregroundColor(PlantPotChrome.ink)
                }
                .opacity(appeared ? 1 : 0)
                .offset(x: appeared ? 0 : (isDo ? -8 : 8))
                .animation(
                    .spring(response: 0.45, dampingFraction: 0.84).delay(Double(index) * 0.06 + 0.12),
                    value: appeared
                )
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(
                    isDo
                        ? PlantPotChrome.sage.opacity(0.28)
                        : PlantPotTheme.danger.opacity(0.12)
                )
        )
    }

    private func playEntrance() {
        appeared = false
        pulse = false
        guard reduceMotion == false else {
            appeared = true
            pulse = true
            return
        }
        withAnimation(.spring(response: 0.5, dampingFraction: 0.86)) {
            appeared = true
        }
        withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) {
            pulse = true
        }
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
