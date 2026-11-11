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
        VStack(spacing: 0) {
            HStack {
                Text("Analysing")
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(PlantPotChrome.forest)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(PlantPotChrome.sage.opacity(0.4)))
                Spacer()
                Button("Cancel", action: cancel)
                    .font(PlantPotChrome.heading(15))
                    .foregroundColor(PlantPotChrome.forest)
                    .frame(minHeight: 44)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)

            Spacer(minLength: 20)

            if let message = status.errorMessage {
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
                .padding(20)
            } else {
                scanning
            }

            Spacer()

            if showsContinue {
                VStack(spacing: 8) {
                    PlantPotPrimaryButton(title: "See the diagnosis", action: seeDiagnosis)
                    Text("Ready when you are")
                        .font(PlantPotChrome.caption(12))
                        .foregroundColor(PlantPotChrome.muted)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 28)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            } else if status.isLoading {
                Text("Button appears when analysis completes.")
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(PlantPotChrome.muted)
                    .padding(.bottom, 28)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(PlantPotChrome.cream.ignoresSafeArea())
        .animation(.easeInOut(duration: 0.3), value: showsContinue)
        .task(id: status.isLoading) { await runChecks() }
    }

    private var showsContinue: Bool {
        status.isLoading == false && status.errorMessage == nil && finishedCount >= checks.count
    }

    private var scanning: some View {
        VStack(spacing: 22) {
            if status.isLoading {
                ProgressView()
                    .controlSize(.large)
                    .tint(PlantPotChrome.forest)
            }

            Text(title)
                .font(PlantPotChrome.title(24))
                .foregroundColor(PlantPotChrome.ink)
                .multilineTextAlignment(.center)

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
            .padding(.horizontal, 20)

            ProgressView(value: progress)
                .tint(PlantPotChrome.forest)
                .padding(.horizontal, 20)
                .animation(.easeInOut(duration: 0.25), value: progress)
        }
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

    private var title: String {
        if finishedCount >= checks.count {
            return "Almost ready"
        }
        if let plantName, plantName.isEmpty == false {
            return "Checking your \(plantName)"
        }
        return "Checking your plant"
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
