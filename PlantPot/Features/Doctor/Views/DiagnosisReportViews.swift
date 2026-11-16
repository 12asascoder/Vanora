import SwiftUI

/// Sure / unsure diagnosis body used by `DiagnosisView`.
struct DiagnosisReportView: View {
    var diagnosis: Diagnosis

    var body: some View {
        if diagnosis.isUnsure {
            unsureContent
        } else {
            sureContent
        }
    }

    private var unsureContent: some View {
        Group {
            Text("Not sure yet")
                .font(PlantPotChrome.title(28))
                .foregroundColor(PlantPotTheme.danger)
            Text("Take a clearer photo of one affected leaf in good light.")
                .font(PlantPotChrome.body(15))
                .foregroundColor(PlantPotChrome.muted)
        }
    }

    private var sureContent: some View {
        Group {
            Text(eyebrow)
                .font(PlantPotChrome.caption(12))
                .foregroundColor(PlantPotChrome.forest)
                .textCase(.uppercase)
                .tracking(0.7)

            Text(issueTitle)
                .font(PlantPotChrome.title(30))
                .foregroundColor(PlantPotChrome.ink)

            HStack(spacing: 8) {
                badge("Needs attention", fill: PlantPotChrome.needsCare.opacity(0.35))
                badge(matchLabel, fill: PlantPotChrome.sage.opacity(0.45))
            }

            Text(RecoveryCopy.recoveryEstimate(days: estimateDays))
                .font(PlantPotChrome.body(14))
                .foregroundColor(PlantPotChrome.muted)

            happeningCard
            signsCard
            careStepsCard
        }
    }

    private var happeningCard: some View {
        DiagnosisSectionCard(title: "What’s happening") {
            Text(
                diagnosis.explanation.isEmpty
                    ? "We matched common signs for this issue on your plant."
                    : diagnosis.explanation
            )
            .font(PlantPotChrome.body(15))
            .foregroundColor(PlantPotChrome.muted)
        }
    }

    private var signsCard: some View {
        DiagnosisSectionCard(title: "Signs we matched") {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(Array(points.enumerated()), id: \.offset) { index, point in
                    HStack(alignment: .top, spacing: 10) {
                        Text("\(index + 1).")
                            .font(PlantPotChrome.heading(14))
                            .foregroundColor(PlantPotChrome.forest)
                        Text(point)
                            .font(PlantPotChrome.body(14))
                            .foregroundColor(PlantPotChrome.ink)
                    }
                }
            }
        }
    }

    private var careStepsCard: some View {
        DiagnosisSectionCard(title: "What you can do") {
            if diagnosis.steps.isEmpty {
                Text("No sourced care steps yet.")
                    .font(PlantPotChrome.body(14))
                    .foregroundColor(PlantPotChrome.muted)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(Array(diagnosis.steps.prefix(4).enumerated()), id: \.element.id) { index, step in
                        careStepRow(index: index, step: step)
                    }
                }
            }
        }
    }

    private func careStepRow(index: Int, step: CareStep) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(index + 1). \(step.title)")
                .font(PlantPotChrome.heading(14))
                .foregroundColor(PlantPotChrome.ink)
            if step.detail.isEmpty == false {
                Text(step.detail)
                    .font(PlantPotChrome.body(13))
                    .foregroundColor(PlantPotChrome.muted)
            }
            if step.sourceName.isEmpty == false {
                Text("Source: \(step.sourceName)")
                    .font(PlantPotChrome.caption(11))
                    .foregroundColor(PlantPotChrome.forest)
            }
        }
    }

    private func badge(_ text: String, fill: Color) -> some View {
        Text(text)
            .font(PlantPotChrome.caption(11))
            .foregroundColor(PlantPotChrome.ink)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Capsule().fill(fill))
    }

    private var eyebrow: String {
        let plant = CareGardenPlantMatcher.displayName(from: diagnosis.plantName)
        if plant == "this plant" || plant.isEmpty {
            return "Most likely"
        }
        return "\(plant) · most likely"
    }

    private var issueTitle: String {
        let name = diagnosis.diseaseName.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? "Needs attention" : name
    }

    private var matchLabel: String {
        let percent = Int((min(max(diagnosis.confidence, 0), 1) * 100).rounded())
        return percent > 0 ? "\(percent)% match" : "Likely match"
    }

    private var estimateDays: Int {
        DiseaseRecoveryLibrary.plan(forDiseaseName: diagnosis.diseaseName).protocolDays
    }

    private var points: [String] {
        DiseaseCopy.points(for: diagnosis.diseaseName, explanation: diagnosis.explanation)
    }
}

struct DiagnosisSectionCard<Content: View>: View {
    var title: String
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(PlantPotChrome.heading(17))
                .foregroundColor(PlantPotChrome.ink)
            content()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(PlantPotChrome.card.opacity(0.96))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
        )
    }
}

// MARK: - Previews
#Preview("Diagnosis report") {
    ScrollView {
        DiagnosisReportView(diagnosis: .preview)
            .padding()
    }
    .background(PlantPotChrome.cream)
}
