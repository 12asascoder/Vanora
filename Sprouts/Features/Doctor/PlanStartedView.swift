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

    @State private var burst = false

    private let pieces = [
        ConfettiPiece(id: 0, offsetX: -110, offsetY: -30, color: .orange),
        ConfettiPiece(id: 1, offsetX: 120, offsetY: -50, color: .pink),
        ConfettiPiece(id: 2, offsetX: -70, offsetY: 40, color: .blue),
        ConfettiPiece(id: 3, offsetX: 80, offsetY: 30, color: .yellow),
        ConfettiPiece(id: 4, offsetX: 10, offsetY: -80, color: .mint),
        ConfettiPiece(id: 5, offsetX: -130, offsetY: 10, color: .red)
    ]

    var body: some View {
        SproutScreen {
            VStack(spacing: 22) {
                if plantName.isEmpty && dayCount == 0 {
                    SproutStateMessage(
                        title: "No plan yet",
                        message: "A recovery plan appears here only after a sourced diagnosis is saved.",
                        retryTitle: nil,
                        onRetry: nil
                    )
                } else if dayCount == 0 && taskCount == 0 && plantName == "…" {
                    ProgressView("Saving the plan")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    celebration
                    Button("Open Recovery Track", action: open)
                        .buttonStyle(SproutButtonStyle())
                }
            }
            .padding(Theme.pad)
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear(perform: play)
    }

    private var celebration: some View {
        VStack(spacing: 16) {
            ZStack {
                if reduceMotion == false {
                    ForEach(pieces) { piece in
                        RoundedRectangle(cornerRadius: 3)
                            .fill(piece.color)
                            .frame(width: 10, height: 14)
                            .offset(x: burst ? piece.offsetX : 0, y: burst ? piece.offsetY : 0)
                            .opacity(burst ? 1 : 0)
                    }
                }
                ProudView(mood: .happy, size: 190)
            }
            .frame(height: 280)
            .accessibilityElement(children: .combine)
            Text("Recovery plan started")
                .font(.title.weight(.bold))
                .foregroundStyle(Theme.ink(scheme))
                .multilineTextAlignment(.center)
            Text(summary)
                .font(.body)
                .foregroundStyle(Theme.muted(scheme))
            Text("+20 XP")
                .font(.headline)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Theme.chip, in: Capsule())
                .foregroundStyle(Theme.primary)
        }
        .frame(maxHeight: .infinity)
    }

    private var summary: String {
        let name = plantName.isEmpty ? "Your plant" : plantName
        return "\(name) · \(dayCount) days · \(taskCount) care tasks"
    }

    private func play() {
        guard reduceMotion == false, plantName.isEmpty == false else {
            return
        }
        withAnimation(.spring(duration: 0.8)) {
            burst = true
        }
    }

    private func open() {
        Haptics.success()
        onOpenTrack()
    }
}

#if DEBUG
#Preview("Plan empty") {
    PlanStartedView(plantName: "", dayCount: 0, taskCount: 0, onOpenTrack: {})
}

#Preview("Plan loading") {
    PlanStartedView(plantName: "…", dayCount: 0, taskCount: 0, onOpenTrack: {})
}
#endif
