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
                    header
                    content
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

    private var header: some View {
        HStack {
            PlantPotBackButton(action: goBack)
            Text("Diagnosis")
                .font(PlantPotChrome.title(24))
                .foregroundColor(PlantPotChrome.ink)
            Spacer()
        }
    }

    @ViewBuilder
    private var content: some View {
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
            DiagnosisReportView(diagnosis: diagnosis)
        } else {
            Text("Photograph a plant to see a result.")
                .font(PlantPotChrome.body(15))
                .foregroundColor(PlantPotChrome.muted)
            PlantPotPrimaryButton(title: "Scan a plant", action: scan)
        }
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
