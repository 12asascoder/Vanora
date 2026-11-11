import SwiftUI

struct RecoveryStepDemoView: View {
    var track: RecoveryTrack
    var task: RecoveryTask
    var stepIndex: Int
    var onClose: () -> Void
    var onMarkDone: () -> Void
    var onSkip: () -> Void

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
                SproutBackButton(action: onClose)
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
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(PlantPotChrome.sage.opacity(0.35))
                        .frame(height: 160)
                        .overlay {
                            RecoveryDemoArt()
                                .padding(20)
                        }

                    Text(task.title)
                        .font(PlantPotChrome.title(26))
                        .foregroundColor(PlantPotChrome.ink)

                    doDontCard(isDo: true, items: Array(dos))
                    doDontCard(isDo: false, items: donts)

                    Text("Why: \(RecoveryCopy.why(for: task))")
                        .font(PlantPotChrome.body(13))
                        .foregroundColor(PlantPotChrome.muted)
                }
                .padding(20)
                .padding(.bottom, 120)
            }

            HStack(spacing: 12) {
                Button(action: onSkip) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(PlantPotChrome.forest)
                        .frame(width: 48, height: 48)
                        .background(Circle().fill(PlantPotChrome.card))
                        .overlay(Circle().stroke(PlantPotChrome.forest.opacity(0.2), lineWidth: 1))
                }
                .buttonStyle(.plain)

                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        onMarkDone()
                    }
                } label: {
                    Label(
                        finishTitle,
                        systemImage: "checkmark"
                    )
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
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
            .background(PlantPotChrome.cream.ignoresSafeArea(edges: .bottom))
        }
        .background(PlantPotChrome.cream.ignoresSafeArea())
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
            }
        }
    }

    private func doDontCard(isDo: Bool, items: [String]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(isDo ? "Do" : "Don’t")
                .font(PlantPotChrome.heading(15))
                .foregroundColor(isDo ? PlantPotChrome.forest : SproutTheme.danger)
            ForEach(items, id: \.self) { item in
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: isDo ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundColor(isDo ? PlantPotChrome.forest : SproutTheme.danger)
                    Text(item)
                        .font(PlantPotChrome.body(14))
                        .foregroundColor(PlantPotChrome.ink)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(
                    isDo
                        ? PlantPotChrome.sage.opacity(0.28)
                        : SproutTheme.danger.opacity(0.12)
                )
        )
    }
}

struct RecoveryDemoArt: View {
    var body: some View {
        Image(systemName: "leaf.circle.fill")
            .font(.system(size: 64))
            .foregroundColor(PlantPotChrome.forest)
            .accessibilityHidden(true)
    }
}
