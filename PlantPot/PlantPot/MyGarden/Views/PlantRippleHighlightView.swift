import SwiftUI

/// Thin, translucent white circular outline that continuously expands outward
/// and fades away in a subtle repeating ripple for newly added plants.
struct PlantRippleHighlightView: View {
    var diameter: CGFloat = 84
    var durationSeconds: Double = 3.6
    var onFinished: () -> Void = {}

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var ripple1 = false
    @State private var ripple2 = false
    @State private var isVisible = true

    var body: some View {
        if isVisible && !reduceMotion {
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(ripple1 ? 0 : 0.8), lineWidth: 1.6)
                    .scaleEffect(ripple1 ? 1.45 : 0.9)
                Circle()
                    .stroke(Color.white.opacity(ripple2 ? 0 : 0.8), lineWidth: 1.6)
                    .scaleEffect(ripple2 ? 1.45 : 0.9)
            }
            .frame(width: diameter, height: diameter)
            .allowsHitTesting(false)
            .onAppear {
                withAnimation(
                    .easeOut(duration: 1.2)
                        .repeatCount(3, autoreverses: false)
                ) {
                    ripple1 = true
                }
                withAnimation(
                    .easeOut(duration: 1.2)
                        .delay(0.4)
                        .repeatCount(3, autoreverses: false)
                ) {
                    ripple2 = true
                }
                Task { @MainActor in
                    let delayMs = Int(durationSeconds * 1000)
                    try? await Task.sleep(for: .milliseconds(delayMs))
                    withAnimation(.easeOut(duration: 0.3)) {
                        isVisible = false
                    }
                    onFinished()
                }
            }
        }
    }
}
