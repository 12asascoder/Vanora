import SwiftUI

nonisolated struct LeafShape: Shape {
    func path(in rect: CGRect) -> Path {
        let width = rect.width
        let height = rect.height
        let base = CGPoint(x: rect.minX + width * 0.04, y: rect.maxY - height * 0.04)
        let tip = CGPoint(x: rect.maxX - width * 0.04, y: rect.minY + height * 0.04)
        var path = Path()
        path.move(to: base)
        path.addCurve(
            to: tip,
            control1: CGPoint(x: rect.minX - width * 0.05, y: rect.minY + height * 0.35),
            control2: CGPoint(x: rect.minX + width * 0.45, y: rect.minY - height * 0.02)
        )
        path.addCurve(
            to: base,
            control1: CGPoint(x: rect.maxX, y: rect.minY + height * 0.55),
            control2: CGPoint(x: rect.minX + width * 0.5, y: rect.maxY + height * 0.02)
        )
        path.closeSubpath()
        return path
    }
}

nonisolated struct LeafVeinShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + rect.width * 0.07, y: rect.maxY - rect.height * 0.07))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX - rect.width * 0.1, y: rect.minY + rect.height * 0.1),
            control: CGPoint(x: rect.minX + rect.width * 0.35, y: rect.minY + rect.height * 0.5)
        )
        return path
    }
}

nonisolated struct CheckmarkShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + rect.width * 0.2, y: rect.minY + rect.height * 0.52))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.42, y: rect.minY + rect.height * 0.72))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.8, y: rect.minY + rect.height * 0.3))
        return path
    }
}

/// Two crossed blades with ring handles. `openDegrees` is the angle between the blades.
nonisolated struct ScissorsShape: Shape {
    var openDegrees: Double

    var animatableData: Double {
        get { openDegrees }
        set { openDegrees = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let size = min(rect.width, rect.height)
        let pivot = CGPoint(x: rect.midX, y: rect.midY)
        var path = Path()
        let handleSpread = 24.0
        for side in [1.0, -1.0] {
            // Each piece pivots as one: the blade goes up-right, the handle crosses to the other side.
            let bladeAngle = (-45 + side * openDegrees / 2) * .pi / 180
            let handleAngle = (135 - side * (handleSpread - openDegrees / 2)) * .pi / 180
            let ringReach = size * 0.27
            let ringRadius = size * 0.09
            let ringCentre = CGPoint(
                x: pivot.x + CGFloat(cos(handleAngle)) * ringReach,
                y: pivot.y + CGFloat(sin(handleAngle)) * ringReach
            )
            let ringEdge = CGPoint(
                x: pivot.x + CGFloat(cos(handleAngle)) * (ringReach - ringRadius),
                y: pivot.y + CGFloat(sin(handleAngle)) * (ringReach - ringRadius)
            )
            let tip = CGPoint(
                x: pivot.x + CGFloat(cos(bladeAngle)) * size * 0.46,
                y: pivot.y + CGFloat(sin(bladeAngle)) * size * 0.46
            )
            path.addEllipse(in: CGRect(
                x: ringCentre.x - ringRadius,
                y: ringCentre.y - ringRadius,
                width: ringRadius * 2,
                height: ringRadius * 2
            ))
            path.move(to: ringEdge)
            path.addLine(to: pivot)
            path.addLine(to: tip)
        }
        return path
    }
}

private struct HeroFrame {
    var blade = Motion.bladeRestDegrees
    var spot = 1.0
}

/// A spotted leaf that sways, with scissors that snip a spot away every few seconds.
/// The loop pauses off screen, in the background and with Reduce Motion.
struct LeafHeroView: View {
    enum Tool { case scissors, cloth }

    var tool: Tool = .scissors
    var allClean: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var isVisible = false

    private struct Spot {
        let across: CGFloat
        let down: CGFloat
        let size: CGFloat
    }

    private static let spots = [
        Spot(across: 0.52, down: 0.3, size: 0.15),
        Spot(across: 0.26, down: 0.64, size: 0.1),
        Spot(across: 0.64, down: 0.55, size: 0.11)
    ]
    private static let leafSide: CGFloat = 104

    private var isLooping: Bool {
        isVisible && scenePhase == .active && reduceMotion == false
    }

    var body: some View {
        TimelineView(.animation(paused: isLooping == false)) { timeline in
            let sway = isLooping ? swayAngle(at: timeline.date) : 0
            KeyframeAnimator(initialValue: HeroFrame(), repeating: isLooping && allClean == false) { frame in
                scene(frame: frame, sway: sway)
            } keyframes: { _ in
                snipKeyframes
            }
        }
        .frame(width: 200, height: 130)
        .onAppear { isVisible = true }
        .onDisappear { isVisible = false }
        .accessibilityHidden(true)
    }

    @KeyframesBuilder<HeroFrame>
    private var snipKeyframes: some Keyframes<HeroFrame> {
        KeyframeTrack(\.blade) {
            LinearKeyframe(Motion.bladeRestDegrees, duration: Motion.snipHold)
            SpringKeyframe(0, duration: Motion.snipOpen, spring: .snappy)
            SpringKeyframe(Motion.bladeRestDegrees, duration: Motion.snipClose, spring: .bouncy)
            LinearKeyframe(Motion.bladeRestDegrees, duration: Motion.snipTail)
        }
        KeyframeTrack(\.spot) {
            LinearKeyframe(1, duration: Motion.snipHold + Motion.snipOpen)
            CubicKeyframe(0, duration: Motion.spotShrink)
            LinearKeyframe(0, duration: Motion.spotHold)
            CubicKeyframe(1, duration: Motion.spotRegrow)
        }
    }

    private func swayAngle(at date: Date) -> Double {
        sin(date.timeIntervalSinceReferenceDate * 2 * .pi / Motion.swayPeriod) * Motion.swayDegrees
    }

    private func scene(frame: HeroFrame, sway: Double) -> some View {
        ZStack {
            leaf(frame: frame, sway: sway)
                .offset(x: -34, y: 4)
            toolView(frame: frame)
            if allClean {
                Image(systemName: "sparkles")
                    .font(.title)
                    .foregroundStyle(RecoveryPalette.sparkle)
                    .symbolEffect(.bounce, value: allClean)
                    .offset(x: 14, y: -42)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(Motion.allClean, value: allClean)
    }

    @ViewBuilder
    private func toolView(frame: HeroFrame) -> some View {
        switch tool {
        case .scissors:
            ScissorsShape(openDegrees: frame.blade)
                .stroke(
                    RecoveryPalette.danger,
                    style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round)
                )
                .frame(width: 84, height: 84)
                .offset(x: 46, y: 8)
        case .cloth:
            // The "blade" track doubles as the wipe: the cloth sweeps toward the leaf and back.
            let sweep = 1 - frame.blade / Motion.bladeRestDegrees
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(RecoveryPalette.card)
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(RecoveryPalette.ring, lineWidth: 2)
                )
                .frame(width: 46, height: 34)
                .rotationEffect(.degrees(-18))
                .offset(x: 50 - 56 * sweep, y: 14 - 10 * sweep)
        }
    }

    private func leaf(frame: HeroFrame, sway: Double) -> some View {
        let side = Self.leafSide
        return ZStack {
            LeafShape().fill(RecoveryPalette.leaf)
            LeafVeinShape()
                .stroke(Color.white.opacity(0.85), style: StrokeStyle(lineWidth: 3, lineCap: .round))
            ForEach(Array(Self.spots.enumerated()), id: \.offset) { index, spot in
                let scale = allClean ? 0 : (index == 0 ? frame.spot : 1)
                Circle()
                    .fill(RecoveryPalette.spot)
                    .frame(width: spot.size * side, height: spot.size * side)
                    .scaleEffect(scale)
                    .opacity(scale)
                    .offset(x: (spot.across - 0.5) * side, y: (spot.down - 0.5) * side)
            }
            .animation(Motion.allClean, value: allClean)
        }
        .frame(width: side, height: side)
        .rotationEffect(.degrees(sway), anchor: UnitPoint(x: 0.04, y: 0.96))
    }
}

#Preview("Leaf hero") {
    struct Host: View {
        @State private var clean = false
        var body: some View {
            VStack(spacing: 20) {
                LeafHeroView(allClean: clean)
                    .frame(maxWidth: .infinity)
                    .background(RoundedRectangle(cornerRadius: 24).fill(RecoveryPalette.primaryLight))
                Toggle("All clean", isOn: $clean)
            }
            .padding()
            .background(RecoveryPalette.background)
        }
    }
    return Host()
}
