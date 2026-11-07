import SwiftUI

/// Gentle breeze: rotates a view back and forth around an anchor (usually its base).
/// Each instance has its own phase and period so nothing moves in lock-step.
struct SwayModifier: ViewModifier {
    var degrees: Double
    var duration: Double
    var phase: Double = 0
    var anchor: UnitPoint = .bottom

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.gardenAnimates) private var gardenAnimates
    @Environment(\.gardenAmbientPaused) private var gardenAmbientPaused
    @State private var swung = false

    private var motionAllowed: Bool {
        GardenMotion.allowed(animates: gardenAnimates, paused: gardenAmbientPaused, reduceMotion: reduceMotion)
    }

    func body(content: Content) -> some View {
        content
            .rotationEffect(.degrees(swung ? degrees : -degrees), anchor: anchor)
            .animation(
                motionAllowed
                    ? .easeInOut(duration: duration).repeatForever(autoreverses: true).delay(phase)
                    : nil,
                value: swung
            )
            .onAppear { if motionAllowed { swung = true } }
    }
}

extension View {
    func sway(degrees: Double, duration: Double, phase: Double = 0, anchor: UnitPoint = .bottom) -> some View {
        modifier(SwayModifier(degrees: degrees, duration: duration, phase: phase, anchor: anchor))
    }
}

/// A small wild flower that sways in the breeze. `height` is in points.
struct SwayingFlower: View {
    let color: Color
    let height: CGFloat
    var phase: Double = 0

    var body: some View {
        let head = height * 0.34
        ZStack(alignment: .bottom) {
            Capsule()
                .fill(Color(hex: 0x5B8C45))
                .frame(width: max(0.8, height * 0.06), height: height * 0.75)
            Ellipse()
                .fill(Color(hex: 0x6FA34A))
                .frame(width: height * 0.26, height: height * 0.12)
                .rotationEffect(.degrees(-28))
                .offset(x: height * 0.12, y: -height * 0.18)
            ZStack {
                ForEach(0..<5, id: \.self) { i in
                    Ellipse()
                        .fill(color)
                        .frame(width: head * 0.5, height: head * 0.62)
                        .offset(y: -head * 0.3)
                        .rotationEffect(.degrees(Double(i) * 72))
                }
                Circle().fill(Palette.sun).frame(width: head * 0.36, height: head * 0.36)
            }
            .frame(width: head, height: head)
            .offset(y: -height * 0.62)
        }
        .frame(width: height * 0.6, height: height, alignment: .bottom)
        .sway(degrees: 4, duration: 2.4 + phase * 0.4, phase: phase * 0.5)
    }
}
