import SwiftUI

struct AnalysingView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var plantName: String?
    var userNotes: String = ""
    var status: ScreenStatus
    var onCancel: () -> Void
    var onRetry: () -> Void
    var onSeeDiagnosis: () -> Void = {}

    @State private var finishedCount = 0

    private let checks = [
        "Reading your description",
        "Looking at leaf patterns",
        "Matching known plant problems",
        "Writing a recovery plan"
    ]

    var body: some View {
        // The scene fills everything above the sheet, so no empty band is left between them.
        VStack(spacing: -28) {
            // The plant clinic beside the cottage, with the patient in the stall.
            SetupGardenHeader(
                focus: GardenStations.clinicCenter,
                unit: 10.5,
                plants: [
                    GardenPlant(
                        id: "analyse-lily",
                        name: "Peace lily",
                        kind: .peaceLily,
                        health: .needsCare,
                        spot: "Plant clinic",
                        base: GardenSlots.clinic,
                        scale: GardenSlots.clinicScale,
                        tagY: GardenSlots.clinicTagY,
                        isPotted: true,
                        clinicDay: 1
                    )
                ],
                showsGardener: false
            ) { _, _ in
                EmptyView()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()
            .ignoresSafeArea(edges: .top)
            .allowsHitTesting(false)
            .overlay(alignment: .top) { topBar }

            sheet
        }
        .background(GardenPalette.canvas.ignoresSafeArea())
        .task(id: status.isLoading) { await runChecks() }
        .onChange(of: showsContinue, initial: true) { _, isDone in
            if isDone {
                seeDiagnosis()
            }
        }
    }

    private var topBar: some View {
        HStack {
            Text("Analysing")
                .font(PlantPotChrome.caption(12))
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Capsule().fill(Color.black.opacity(0.35)))
            Spacer()
            Button("Cancel", action: cancel)
                .font(PlantPotChrome.heading(15))
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Capsule().fill(Color.black.opacity(0.28)))
                .frame(minHeight: 44)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    private var sheet: some View {
        VStack(spacing: 18) {
            if let message = status.errorMessage {
                errorBlock(message)
            } else {
                checklistCard
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 24)
        .padding(.bottom, 28)
        .frame(maxWidth: .infinity)
        .fertiliserSheet()
    }

    private func errorBlock(_ message: String) -> some View {
        VStack(spacing: 12) {
            Text("Not sure yet")
                .font(PlantPotChrome.title(24))
                .foregroundColor(PlantPotChrome.ink)
            Text(message)
                .font(PlantPotChrome.body(15))
                .foregroundColor(PlantPotChrome.muted)
                .multilineTextAlignment(.center)
            PlantPotPrimaryButton(title: "Try again", action: onRetry)
        }
    }

    private var checklistCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(checks.indices, id: \.self) { index in
                HStack(spacing: 10) {
                    Image(systemName: index < finishedCount ? "checkmark.circle.fill" : "circle")
                        .foregroundColor(PlantPotChrome.forest)
                        .scaleEffect(index < finishedCount ? 1.05 : 1)
                        .animation(.easeInOut(duration: 0.25), value: finishedCount)
                    Text(checks[index])
                        .font(PlantPotChrome.body(15))
                        .foregroundColor(PlantPotChrome.ink)
                }
            }

            if quote.isEmpty == false {
                Text("“\(quote)”")
                    .font(PlantPotChrome.body(14).italic())
                    .foregroundColor(PlantPotChrome.muted)
                    .padding(.top, 4)
            }

            ProgressView(value: progress)
                .tint(PlantPotChrome.forest)
                .animation(.easeInOut(duration: 0.25), value: progress)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(PlantPotChrome.card.opacity(0.96))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
        )
    }

    private var showsContinue: Bool {
        status.isLoading == false && status.errorMessage == nil && finishedCount >= checks.count
    }

    private var quote: String {
        let trimmed = userNotes.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false else {
            return ""
        }
        if trimmed.count > 90 {
            return String(trimmed.prefix(87)) + "…"
        }
        return trimmed
    }

    private var progress: Double {
        Double(finishedCount) / Double(max(checks.count, 1))
    }

    private func cancel() {
        Haptics.tap()
        onCancel()
    }

    private func seeDiagnosis() {
        Haptics.tap()
        onSeeDiagnosis()
    }

    private func runChecks() async {
        finishedCount = 0
        if status.isLoading == false, status.errorMessage == nil {
            finishedCount = checks.count
            return
        }
        guard status.isLoading else {
            return
        }
        if reduceMotion {
            finishedCount = checks.count
            return
        }
        for index in checks.indices {
            try? await Task.sleep(for: .milliseconds(650))
            withAnimation(.easeInOut(duration: 0.25)) {
                finishedCount = index + 1
            }
        }
    }
}

#Preview {
    AnalysingView(
        plantName: "Cherry tomato",
        userNotes: "Dark patches on the lower leaves since the rain…",
        status: ScreenStatus(isLoading: true),
        onCancel: {},
        onRetry: {}
    )
}
