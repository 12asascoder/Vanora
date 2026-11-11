import SwiftUI

struct DiagnosisView: View {
    var diagnosis: Diagnosis?
    var status: ScreenStatus
    var onStartPlan: () -> Void
    var onScanAnother: () -> Void
    var onBack: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        SproutBackButton(action: goBack)
                        Text("Diagnosis")
                            .font(PlantPotChrome.title(24))
                            .foregroundColor(PlantPotChrome.ink)
                        Spacer()
                    }

                    if status.isLoading {
                        ProgressView("Opening the diagnosis")
                            .tint(PlantPotChrome.forest)
                            .frame(maxWidth: .infinity, minHeight: 180)
                    } else if let message = status.errorMessage, diagnosis == nil {
                        Text(message)
                            .font(PlantPotChrome.body(15))
                            .foregroundColor(PlantPotChrome.muted)
                        PlantPotPrimaryButton(title: "Scan another plant", action: scan)
                    } else if let diagnosis {
                        report(diagnosis)
                    } else {
                        Text("Photograph a plant to see a result.")
                            .font(PlantPotChrome.body(15))
                            .foregroundColor(PlantPotChrome.muted)
                        PlantPotPrimaryButton(title: "Scan a plant", action: scan)
                    }
                }
                .padding(20)
                .padding(.bottom, 120)
            }

            footer
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
                .background(PlantPotChrome.cream.ignoresSafeArea(edges: .bottom))
        }
        .background(PlantPotChrome.cream.ignoresSafeArea())
    }

    @ViewBuilder
    private func report(_ diagnosis: Diagnosis) -> some View {
        if diagnosis.isUnsure {
            Text("Not sure yet")
                .font(PlantPotChrome.title(28))
                .foregroundColor(SproutTheme.danger)
            Text("Take a clearer photo of one affected leaf in good light.")
                .font(PlantPotChrome.body(15))
                .foregroundColor(PlantPotChrome.muted)
        } else {
            Text(possibleIssue(diagnosis.diseaseName))
                .font(PlantPotChrome.title(28))
                .foregroundColor(SproutTheme.danger)

            sectionCard(title: "What’s happening") {
                Text(diagnosis.explanation.isEmpty
                     ? "We matched common signs for this issue on your plant."
                     : diagnosis.explanation)
                    .font(PlantPotChrome.body(15))
                    .foregroundColor(PlantPotChrome.muted)
            }

            sectionCard(title: "Signs we matched") {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(diseasePoints(diagnosis), id: \.self) { point in
                        HStack(alignment: .top, spacing: 8) {
                            Circle()
                                .fill(PlantPotChrome.forest)
                                .frame(width: 6, height: 6)
                                .padding(.top, 6)
                            Text(point)
                                .font(PlantPotChrome.body(14))
                                .foregroundColor(PlantPotChrome.ink)
                        }
                    }
                }
            }
        }
    }

    private func sectionCard<Content: View>(
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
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

    @ViewBuilder
    private var footer: some View {
        if let diagnosis, status.isLoading == false {
            if diagnosis.isUnsure {
                PlantPotPrimaryButton(title: "Take a clearer photo", action: scan)
            } else {
                VStack(spacing: 10) {
                    PlantPotPrimaryButton(title: "Start recovery", action: start)
                    Button("Check another plant", action: scan)
                        .font(PlantPotChrome.heading(14))
                        .foregroundColor(PlantPotChrome.muted)
                }
            }
        }
    }

    private func possibleIssue(_ name: String) -> String {
        name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? "Needs attention"
            : name
    }

    private func diseasePoints(_ diagnosis: Diagnosis) -> [String] {
        DiseaseCopy.points(for: diagnosis.diseaseName, explanation: diagnosis.explanation)
    }

    private func goBack() {
        Haptics.tap()
        onBack()
    }

    private func scan() {
        Haptics.tap()
        onScanAnother()
    }

    private func start() {
        Haptics.tap()
        onStartPlan()
    }
}

#Preview {
    DiagnosisView(
        diagnosis: nil,
        status: ScreenStatus(),
        onStartPlan: {},
        onScanAnother: {},
        onBack: {}
    )
}
