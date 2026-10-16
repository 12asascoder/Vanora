import SwiftUI

struct DiagnosisView: View {
    @Environment(\.colorScheme) private var scheme
    var diagnosis: Diagnosis?
    var status: ScreenStatus
    var onStartPlan: () -> Void
    var onScanAnother: () -> Void
    var onBack: () -> Void

    var body: some View {
        SproutScreen {
            VStack(spacing: 12) {
                SproutTopBar(title: "Plant Diagnosis", backTitle: "Back", onBack: onBack)
                if status.isLoading {
                    ProgressView("Opening the diagnosis")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let message = status.errorMessage, diagnosis == nil {
                    SproutStateMessage(
                        title: "No diagnosis",
                        message: message,
                        retryTitle: "Scan another plant",
                        onRetry: onScanAnother
                    )
                } else if let diagnosis {
                    report(diagnosis)
                } else {
                    SproutStateMessage(
                        title: "No diagnosis yet",
                        message: "Photograph a plant and Proud will only show a result the model is sure about.",
                        retryTitle: "Scan a plant",
                        onRetry: onScanAnother
                    )
                }
            }
            .padding(Theme.pad)
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private func report(_ diagnosis: Diagnosis) -> some View {
        VStack(spacing: 12) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header(diagnosis)
                    if diagnosis.isUnsure {
                        unsureCard
                    } else {
                        issueCard(diagnosis)
                        steps(diagnosis)
                    }
                }
            }
            if diagnosis.isUnsure {
                Button("Take a clearer photo", action: scan)
                    .buttonStyle(SproutButtonStyle())
            } else {
                Button("Scan Another Plant", action: scan)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.muted(scheme))
                    .frame(minHeight: 44)
                Button("Start Recovery Plan", action: start)
                    .buttonStyle(SproutButtonStyle())
            }
        }
    }

    private func header(_ diagnosis: Diagnosis) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Circle()
                    .fill(Theme.primary)
                    .frame(width: 8, height: 8)
                Text(matchLine(diagnosis))
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Theme.primary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Theme.chip, in: Capsule())
            if diagnosis.isUnsure {
                Text("Needs a clearer photo")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Theme.ink(scheme))
            } else {
                plantCard(diagnosis)
            }
        }
    }

    private func plantCard(_ diagnosis: Diagnosis) -> some View {
        SproutCard {
            HStack(spacing: 12) {
                Image(systemName: "leaf.fill")
                    .foregroundStyle(Theme.primary)
                    .frame(width: 58, height: 58)
                    .background(Theme.chip, in: Circle())
                VStack(alignment: .leading, spacing: 4) {
                    Text("Scan complete")
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .foregroundStyle(Theme.primary)
                        .background(Theme.chip, in: Capsule())
                    Text(diagnosis.plantName)
                        .font(.headline)
                        .foregroundStyle(Theme.ink(scheme))
                    if diagnosis.scannedDetail.isEmpty == false {
                        Text(diagnosis.scannedDetail)
                            .font(.caption)
                            .foregroundStyle(Theme.muted(scheme))
                    }
                }
                Spacer()
            }
        }
    }

    private func matchLine(_ diagnosis: Diagnosis) -> String {
        let percent = Int((diagnosis.confidence * 100).rounded())
        return "DIAGNOSTIC ANALYSIS · \(percent)% MATCH"
    }

    private var unsureCard: some View {
        SproutCard {
            Text("Not sure yet. Take a clearer photo of the affected leaf.")
                .foregroundStyle(Theme.ink(scheme))
        }
    }

    private func issueCard(_ diagnosis: Diagnosis) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.caption)
                Text("Needs attention")
                    .font(.caption.weight(.bold))
            }
            .foregroundStyle(Theme.warningInk)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color(red: 1, green: 0.90, blue: 0.88), in: Capsule())
            Text("Possible issue: \(diagnosis.diseaseName)")
                .font(.title2.weight(.bold))
                .foregroundStyle(Theme.ink(scheme))
            if diagnosis.issueNote.isEmpty == false {
                Text(diagnosis.issueNote)
                    .font(.subheadline)
                    .foregroundStyle(Theme.muted(scheme))
            }
            Text(diagnosis.explanation)
                .font(.body)
                .foregroundStyle(Theme.muted(scheme))
        }
        .padding(Theme.pad)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.warning, in: RoundedRectangle(cornerRadius: Theme.radius, style: .continuous))
    }

    private func steps(_ diagnosis: Diagnosis) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("WHAT YOU CAN DO")
                .font(.caption.weight(.bold))
                .foregroundStyle(Theme.ink(scheme))
            let sourced = diagnosis.steps.filter { $0.sourceName.isEmpty == false }
            if sourced.isEmpty {
                Text("No sourced care steps yet.")
                    .foregroundStyle(Theme.muted(scheme))
            } else {
                ForEach(sourced) { step in
                    stepRow(step)
                }
            }
        }
    }

    private func stepRow(_ step: CareStep) -> some View {
        SproutCard {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: step.order == 1 ? "drop.fill" : "arrow.down.to.line")
                    .foregroundStyle(Theme.primary)
                    .frame(width: 42, height: 42)
                    .background(Theme.chip, in: Circle())
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(step.title)
                            .font(.headline)
                            .foregroundStyle(Theme.ink(scheme))
                        Spacer()
                        Text("Step \(step.order)")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(Theme.primary)
                    }
                    Text(step.detail)
                        .font(.subheadline)
                        .foregroundStyle(Theme.muted(scheme))
                    sourceLine(step)
                }
            }
        }
    }

    @ViewBuilder
    private func sourceLine(_ step: CareStep) -> some View {
        if let url = URL(string: step.sourceURL), step.sourceURL.isEmpty == false {
            Link("Source: \(step.sourceName)", destination: url)
                .font(.caption)
        } else if step.sourceName.isEmpty == false {
            Text("Source: \(step.sourceName)")
                .font(.caption)
                .foregroundStyle(Theme.muted(scheme))
        }
    }

    private func start() {
        Haptics.success()
        onStartPlan()
    }

    private func scan() {
        Haptics.tap()
        onScanAnother()
    }
}

#if DEBUG
#Preview("Diagnosis empty") {
    DiagnosisView(diagnosis: nil, status: ScreenStatus(), onStartPlan: {}, onScanAnother: {}, onBack: {})
}

#Preview("Diagnosis loading") {
    DiagnosisView(
        diagnosis: nil,
        status: ScreenStatus(isLoading: true),
        onStartPlan: {},
        onScanAnother: {},
        onBack: {}
    )
}

#Preview("Diagnosis unsure") {
    DiagnosisView(
        diagnosis: Diagnosis(
            plantName: "",
            confidence: 0.42,
            diseaseName: "",
            explanation: "",
            steps: [],
            isUnsure: true
        ),
        status: ScreenStatus(),
        onStartPlan: {},
        onScanAnother: {},
        onBack: {}
    )
}
#endif
