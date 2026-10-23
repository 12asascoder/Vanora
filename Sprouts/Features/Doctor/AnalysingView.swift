import SwiftUI

struct AnalysingView: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var plantName: String?
    var status: ScreenStatus
    var onCancel: () -> Void
    var onRetry: () -> Void

    @State private var finishedCount = 0
    @State private var ripple = false

    private var checks: [String] {
        [
            "Checking photo quality",
            plantLine,
            "Reading leaf patterns",
            "Matching conditions"
        ]
    }

    private var plantLine: String {
        if let plantName, plantName.isEmpty == false {
            return "Checking \(plantName)"
        }
        return "Looking up the plant"
    }

    var body: some View {
        SproutScrollScreen {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Spacer()
                    Button("Cancel", action: cancel)
                        .frame(minHeight: 44)
                }
                if let message = status.errorMessage {
                    SproutStateMessage(
                        title: "Not sure yet",
                        message: message,
                        retryTitle: "Try again",
                        onRetry: onRetry
                    )
                } else if status.isLoading == false {
                    SproutStateMessage(
                        title: "Waiting to analyse",
                        message: "A photo starts the check. Nothing is diagnosed until then.",
                        retryTitle: nil,
                        onRetry: nil
                    )
                } else {
                    scanning
                }
            }
        }
        .task {
            await runChecks()
        }
    }

    private var scanning: some View {
        VStack(spacing: 22) {
            ZStack {
                if reduceMotion == false {
                    Circle()
                        .stroke(Theme.primary.opacity(0.25), lineWidth: 3)
                        .frame(width: ripple ? 230 : 150, height: ripple ? 230 : 150)
                        .opacity(ripple ? 0.15 : 0.7)
                }
                ProgressView()
                    .controlSize(.large)
                    .tint(Theme.primary)
            }
            .frame(height: 240)
            Text(title)
                .font(.title2.weight(.bold))
                .foregroundStyle(Theme.ink(scheme))
                .multilineTextAlignment(.center)
            VStack(alignment: .leading, spacing: 12) {
                ForEach(checks.indices, id: \.self) { index in
                    HStack(spacing: 10) {
                        Image(systemName: index < finishedCount ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(Theme.primary)
                            .accessibilityHidden(true)
                        Text(checks[index])
                            .foregroundStyle(Theme.ink(scheme))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(Theme.pad)
            .background(Theme.card(scheme), in: RoundedRectangle(cornerRadius: Theme.radius))
            ProgressView(value: progress)
                .tint(Theme.primary)
                .accessibilityLabel("Analysis progress")
        }
        .frame(maxWidth: .infinity)
    }

    private var title: String {
        if let plantName, plantName.isEmpty == false {
            return "Checking your \(plantName)"
        }
        return "Checking your plant"
    }

    private var progress: Double {
        guard checks.isEmpty == false else {
            return 0
        }
        return Double(finishedCount) / Double(checks.count)
    }

    private func cancel() {
        Haptics.tap()
        onCancel()
    }

    private func runChecks() async {
        finishedCount = 0
        guard status.isLoading else {
            return
        }
        if reduceMotion {
            return
        }
        withAnimation(.easeOut(duration: 1.2).repeatForever(autoreverses: false)) {
            ripple = true
        }
        for index in checks.indices {
            try? await Task.sleep(for: .milliseconds(700))
            withAnimation(.easeInOut(duration: 0.25)) {
                finishedCount = index + 1
            }
        }
    }
}

#if DEBUG
#Preview("Analysing empty") {
    AnalysingView(plantName: nil, status: ScreenStatus(), onCancel: {}, onRetry: {})
}

#Preview("Analysing loading") {
    AnalysingView(plantName: nil, status: ScreenStatus(isLoading: true), onCancel: {}, onRetry: {})
}

#Preview("Analysing error") {
    AnalysingView(
        plantName: nil,
        status: ScreenStatus(errorMessage: "Not sure yet. Take a clearer photo of the affected leaf."),
        onCancel: {},
        onRetry: {}
    )
}
#endif
