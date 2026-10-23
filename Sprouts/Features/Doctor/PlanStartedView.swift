import SwiftUI

private struct ConfettiPiece: Identifiable {
    var id: Int
    var offsetX: CGFloat
    var offsetY: CGFloat
    var color: Color
}

struct PlanStartedView: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var plantName: String
    var dayCount: Int
    var taskCount: Int
    var onOpenTrack: () -> Void
    var onBack: () -> Void

    @State private var burst = false

    private let pieces = [
        ConfettiPiece(id: 0, offsetX: -92, offsetY: -78, color: Color(red: 0.35, green: 0.78, blue: 0.92)),
        ConfettiPiece(id: 1, offsetX: 88, offsetY: -54, color: Color(red: 1, green: 0.45, blue: 0.55)),
        ConfettiPiece(id: 2, offsetX: -78, offsetY: 18, color: Color(red: 1, green: 0.55, blue: 0.28)),
        ConfettiPiece(id: 3, offsetX: 96, offsetY: 28, color: Color(red: 1, green: 0.78, blue: 0.28)),
        ConfettiPiece(id: 4, offsetX: -108, offsetY: -18, color: Color(red: 0.95, green: 0.32, blue: 0.32)),
        ConfettiPiece(id: 5, offsetX: 42, offsetY: -96, color: Color(red: 0.45, green: 0.72, blue: 1))
    ]

    var body: some View {
        SproutScreen {
            VStack(spacing: 0) {
                SproutTopBar(title: "Plan Started", backTitle: "Back", onBack: goBack)
                    .padding(.horizontal, Theme.pad)
                    .padding(.top, 8)
                if plantName.isEmpty && dayCount == 0 {
                    SproutStateMessage(
                        title: "No plan yet",
                        message: "A recovery plan appears here only after a sourced diagnosis is saved.",
                        retryTitle: nil,
                        onRetry: nil
                    )
                    Spacer()
                } else if dayCount == 0 && taskCount == 0 && plantName == "…" {
                    ProgressView("Saving the plan")
                        .frame(maxWidth: .infinity, minHeight: 220)
                    Spacer()
                } else {
                    Spacer(minLength: 12)
                    celebration
                    Spacer(minLength: 12)
                    stats
                        .padding(.horizontal, Theme.pad)
                    Button(action: open) {
                        Label("Open Recovery Track", systemImage: "leaf.fill")
                    }
                    .buttonStyle(SproutButtonStyle())
                    .padding(.horizontal, Theme.pad)
                    .padding(.top, 16)
                    .padding(.bottom, 18)
                }
            }
        }
        .onAppear(perform: play)
    }

    private var celebration: some View {
        VStack(spacing: 22) {
            ZStack {
                if reduceMotion == false {
                    ForEach(pieces) { piece in
                        RoundedRectangle(cornerRadius: 3)
                            .fill(piece.color)
                            .frame(width: 11, height: 16)
                            .rotationEffect(.degrees(burst ? Double(piece.id * 28) : 0))
                            .offset(x: burst ? piece.offsetX : 0, y: burst ? piece.offsetY : 0)
                            .opacity(burst ? 1 : 0)
                    }
                }
                Circle()
                    .fill(Theme.chip.opacity(0.55))
                    .frame(width: 168, height: 168)
                Circle()
                    .fill(Theme.chip)
                    .frame(width: 132, height: 132)
                Circle()
                    .fill(Theme.primary)
                    .frame(width: 96, height: 96)
                    .overlay {
                        Image(systemName: "checkmark")
                            .font(.system(size: 40, weight: .bold))
                            .foregroundStyle(Theme.chip)
                    }
            }
            .frame(height: 210)
            .accessibilityHidden(true)

            Text("Recovery plan\nstarted")
                .font(.largeTitle.weight(.bold))
                .foregroundStyle(Theme.ink(scheme))
                .multilineTextAlignment(.center)
            Text(blurb)
                .font(.body)
                .foregroundStyle(Theme.muted(scheme))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
        }
    }

    private var stats: some View {
        HStack(spacing: 10) {
            statCard(symbol: "calendar", value: "\(dayCount)", label: "days", fill: Theme.card(scheme))
            statCard(
                symbol: "line.3.horizontal.decrease",
                value: "\(taskCount)",
                label: "care tasks",
                fill: Theme.card(scheme)
            )
            statCard(symbol: "bolt.fill", value: "+20", label: "XP", fill: Theme.primary, light: true)
        }
    }

    private func statCard(
        symbol: String,
        value: String,
        label: String,
        fill: Color,
        light: Bool = false
    ) -> some View {
        VStack(spacing: 8) {
            Image(systemName: symbol)
                .font(.body.weight(.semibold))
                .foregroundStyle(light ? Theme.chip : Theme.primary)
            Text(value)
                .font(.title.weight(.bold))
                .foregroundStyle(light ? Color.white : Theme.ink(scheme))
            Text(label)
                .font(.caption)
                .foregroundStyle(light ? Color.white.opacity(0.85) : Theme.muted(scheme))
        }
        .frame(maxWidth: .infinity, minHeight: 118)
        .background(fill, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: .black.opacity(light || scheme == .dark ? 0 : 0.05), radius: 8, y: 3)
    }

    private var blurb: String {
        let name = plantName.isEmpty ? "Your plant" : plantName
        return "\(name) has \(dayCount) days to bounce back. One small task at a time."
    }

    private func goBack() {
        Haptics.tap()
        onBack()
    }

    private func play() {
        guard reduceMotion == false, plantName.isEmpty == false else {
            return
        }
        withAnimation(.spring(duration: 0.85)) {
            burst = true
        }
    }

    private func open() {
        Haptics.success()
        onOpenTrack()
    }
}

#if DEBUG
#Preview("Plan grape") {
    PlanStartedView(plantName: "Grape", dayCount: 21, taskCount: 21, onOpenTrack: {}, onBack: {})
}
#endif
