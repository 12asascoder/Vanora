import SwiftUI

struct DiagnosisView: View {
    @Environment(\.colorScheme) private var scheme
    var diagnosis: Diagnosis?
    var status: ScreenStatus
    var onStartPlan: () -> Void
    var onScanAnother: () -> Void
    var onBack: () -> Void

    var body: some View {
        SproutPinnedChrome {
            diagnosisHeader
        } content: {
            if status.isLoading {
                ProgressView("Opening the diagnosis")
                    .frame(maxWidth: .infinity, minHeight: 180)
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
                    message: "Photograph a plant to see a result the model is sure about.",
                    retryTitle: "Scan a plant",
                    onRetry: onScanAnother
                )
            }
        } footer: {
            footerActions
        }
    }

    private var diagnosisHeader: some View {
        HStack(spacing: 14) {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.ink(scheme))
                    .frame(width: 42, height: 42)
                    .background(Theme.card(scheme), in: Circle())
                    .shadow(color: .black.opacity(0.05), radius: 6, y: 2)
            }
            .accessibilityLabel("Back")
            Text("Plant Diagnosis")
                .font(.title2.weight(.bold))
                .foregroundStyle(Theme.ink(scheme))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Spacer(minLength: 0)
        }
    }

    @ViewBuilder
    private var footerActions: some View {
        if let diagnosis, status.isLoading == false {
            if diagnosis.isUnsure {
                Button("Take a clearer photo", action: scan)
                    .buttonStyle(SproutButtonStyle())
            } else {
                VStack(spacing: 8) {
                    Button("Scan Another Plant", action: scan)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.muted(scheme))
                        .frame(maxWidth: .infinity, minHeight: 36)
                    Button("Start Recovery", action: start)
                        .buttonStyle(SproutButtonStyle())
                }
            }
        }
    }

    @ViewBuilder
    private func report(_ diagnosis: Diagnosis) -> some View {
        if diagnosis.isUnsure {
            VStack(alignment: .leading, spacing: 6) {
                plantRow(
                    icon: "camera.fill",
                    title: "Not sure yet",
                    analysis: nil
                )
                unsureCard
            }
            .padding(.top, 18)
        } else {
            VStack(alignment: .leading, spacing: 6) {
                plantRow(
                    icon: "leaf.fill",
                    title: diagnosis.plantName.isEmpty ? "Plant" : diagnosis.plantName,
                    analysis: Int((diagnosis.confidence * 100).rounded())
                )
                diagnosisCard(diagnosis)
            }
            .padding(.top, 18)
            steps(diagnosis)
        }
    }

    /// Leaf/plant name/analysis sit on the canvas — not inside the white card.
    /// Plant title is 0.5% larger than Analysis so it stays related but a bit stronger.
    private func plantRow(icon: String, title: String, analysis: Int?) -> some View {
        let analysisSize: CGFloat = 13
        let plantSize = analysisSize * 1.005
        let iconSize = plantSize * 1.15
        let circleSize = plantSize * 2.4
        return HStack(alignment: .center, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: iconSize, weight: .semibold))
                .foregroundStyle(Theme.chip)
                .frame(width: circleSize, height: circleSize)
                .background(Theme.primary, in: Circle())
            Text(title)
                .font(.system(size: plantSize, weight: .bold))
                .foregroundStyle(Theme.ink(scheme))
            Spacer(minLength: 8)
            if let analysis {
                Text("Analysis: \(analysis)%")
                    .font(.system(size: analysisSize, weight: .semibold))
                    .foregroundStyle(Theme.muted(scheme))
            }
        }
    }

    private func diagnosisCard(_ diagnosis: Diagnosis) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Needs Attention")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.warningInk)

            Text(possibleIssue(diagnosis.diseaseName))
                .font(.title3.weight(.bold))
                .foregroundStyle(Theme.ink(scheme))
                .fixedSize(horizontal: false, vertical: true)

            VStack(alignment: .leading, spacing: 6) {
                ForEach(diseasePoints(diagnosis), id: \.self) { point in
                    HStack(alignment: .top, spacing: 8) {
                        Text("•")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(Theme.ink(scheme))
                        Text(point)
                            .font(.body)
                            .foregroundStyle(Theme.muted(scheme))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Theme.card(scheme),
            in: RoundedRectangle(cornerRadius: 22, style: .continuous)
        )
    }

    private var unsureCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Needs Attention")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.warningInk)
            Text("Take a clearer photo of one affected leaf in good light.")
                .font(.body)
                .foregroundStyle(Theme.muted(scheme))
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Theme.card(scheme),
            in: RoundedRectangle(cornerRadius: 22, style: .continuous)
        )
    }

    private func steps(_ diagnosis: Diagnosis) -> some View {
        let sourced = diagnosis.steps.filter { $0.sourceName.isEmpty == false }
        return VStack(alignment: .leading, spacing: 12) {
            Text("What you can do")
                .font(.title3.weight(.bold))
                .foregroundStyle(Theme.ink(scheme))
            if sourced.isEmpty {
                Text("No sourced care steps yet.")
                    .foregroundStyle(Theme.muted(scheme))
            } else {
                ForEach(sourced) { step in
                    stepRow(step)
                }
            }
        }
        .padding(.top, 8)
    }

    private func stepRow(_ step: CareStep) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(step.title)
                .font(.headline)
                .foregroundStyle(Theme.ink(scheme))
                .fixedSize(horizontal: false, vertical: true)
            Text(step.detail)
                .font(.subheadline)
                .foregroundStyle(Theme.muted(scheme))
                .fixedSize(horizontal: false, vertical: true)
            sourceLine(step)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Theme.card(scheme),
            in: RoundedRectangle(cornerRadius: 18, style: .continuous)
        )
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

    private func possibleIssue(_ name: String) -> String {
        if name.isEmpty {
            return "Possible issue"
        }
        return "Possible \(name)"
    }

    private func diseasePoints(_ diagnosis: Diagnosis) -> [String] {
        DiseaseCopy.points(for: diagnosis.diseaseName, explanation: diagnosis.explanation)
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

#Preview("Diagnosis grape") {
    DiagnosisView(
        diagnosis: Diagnosis(
            plantName: "Grape",
            confidence: 0.65,
            diseaseName: "Leaf blight (Isariopsis Leaf Spot)",
            explanation: "Leaf blight is a fungal disease of grape leaves that "
                + "forms irregular spots and can cause early leaf drop in wet weather.",
            steps: [
                CareStep(
                    id: UUID(),
                    order: 1,
                    title: "Clear infected and fallen leaves",
                    detail: "Remove fallen leaves and infected foliage.",
                    sourceName: "University of Kentucky Extension",
                    sourceURL: "https://example.com"
                ),
                CareStep(
                    id: UUID(),
                    order: 2,
                    title: "Open the canopy for air",
                    detail: "Improve airflow around vines.",
                    sourceName: "University of Kentucky Extension",
                    sourceURL: "https://example.com"
                )
            ],
            isUnsure: false
        ),
        status: ScreenStatus(),
        onStartPlan: {},
        onScanAnother: {},
        onBack: {}
    )
}
#endif
