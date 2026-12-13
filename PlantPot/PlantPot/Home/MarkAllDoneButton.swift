import SwiftUI

/// "Mark all done" beside the Today heading. Completes every pending task for today with one tap,
/// and turns into a quiet "All done" badge once nothing is left.
struct MarkAllDoneButton: View {
    /// Tasks still pending today.
    let pendingCount: Int
    let action: () -> Void

    private var isFinished: Bool { pendingCount == 0 }

    var body: some View {
        Button(action: action) {
            Label(
                isFinished ? "All done" : "Mark all done",
                systemImage: isFinished ? "checkmark.circle.fill" : "checkmark.circle"
            )
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(isFinished ? GardenPalette.okInk : GardenPalette.forest)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(
                Capsule().fill(isFinished ? GardenPalette.okSoft : GardenPalette.sageSoft.opacity(0.6))
            )
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(GardenPressStyle())
        .disabled(isFinished)
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: isFinished)
        .accessibilityLabel(
            isFinished
                ? "All of today's tasks are done"
                : "Mark all \(pendingCount) of today's tasks as done"
        )
    }
}

#Preview("Mark all done") {
    VStack(spacing: 16) {
        MarkAllDoneButton(pendingCount: 3) {}
        MarkAllDoneButton(pendingCount: 0) {}
    }
    .padding()
    .background(GardenPalette.canvas)
}
