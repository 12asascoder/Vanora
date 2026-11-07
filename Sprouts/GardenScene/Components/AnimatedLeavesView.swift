import SwiftUI

// MARK: - Growth effect (animatable, staggered per leaf)

/// Scales a leaf from its base as `growth` goes 0 → 1. Leaves with a `delay` appear later, so a
/// plant visibly grows: first the central leaves, then the outer ones, finally flowers/fruit.
struct GrowEffect: ViewModifier, Animatable {
    var growth: Double
    var delay: Double
    var extra: Double

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(growth, extra) }
        set {
            growth = newValue.first
            extra = newValue.second
        }
    }

    func body(content: Content) -> some View {
        let raw = (growth - delay) / max(0.001, 1 - delay)
        let t = min(max(raw, 0), 1)
        let smooth = t * t * (3 - 2 * t)
        let s = delay < 0.001 ? 0.16 + 0.84 * smooth : smooth
        let scale = max(0.0001, s * extra)
        return content
            .scaleEffect(scale, anchor: .bottom)
            .opacity(min(1, scale * 4))
    }
}

// MARK: - Leaf artwork

struct LeafGlyph: View {
    let spec: LeafSpec
    let height: CGFloat

    private var w: CGFloat { max(1, spec.width * height) }
    private var l: CGFloat { max(1, spec.length * height) }
    private var gradient: LinearGradient {
        LinearGradient(colors: [spec.shade, spec.color], startPoint: .bottom, endPoint: .top)
    }

    var body: some View {
        glyph.frame(width: w, height: l)
    }

    @ViewBuilder private var glyph: some View {
        switch spec.form {
        case .blade:   blade
        case .heartOnStalk: heart
        case .frond:   frond
        case .spike:   stalked(head: spike, headHeight: l * 0.42)
        case .bloom:   stalked(head: bloom, headHeight: w)
        case .spathe:  stalked(head: spathe, headHeight: w * 1.45)
        case .fruit:   stalked(head: fruit, headHeight: w)
        }
    }

    // Pointed leaf, optionally banded (snake plant) or spotted (aloe) with a coloured edge.
    private var blade: some View {
        LeafShape(bend: spec.bend)
            .fill(gradient)
            .overlay(patternOverlay)
            .overlay(LeafVein(bend: spec.bend).stroke(spec.shade.opacity(0.5), lineWidth: 0.6))
            .overlay(trimOverlay)
    }

    @ViewBuilder private var patternOverlay: some View {
        switch spec.pattern {
        case .none:
            Color.clear
        case .bands:
            BandLines()
                .stroke(spec.shade.opacity(0.4), lineWidth: 0.9)
                .clipShape(LeafShape(bend: spec.bend))
        case .spots:
            SpotDots()
                .fill(Color.white.opacity(0.55))
                .clipShape(LeafShape(bend: spec.bend))
        }
    }

    @ViewBuilder private var trimOverlay: some View {
        if let trim = spec.trim {
            LeafShape(bend: spec.bend).stroke(trim, lineWidth: 1.1)
        } else {
            Color.clear
        }
    }

    private var heart: some View {
        let heartH = min(l * 0.78, w * 1.05)
        return ZStack {
            Capsule()
                .fill(spec.shade)
                .frame(width: 1.4, height: max(1, l - heartH * 0.45))
                .frame(maxHeight: .infinity, alignment: .bottom)
            HeartLeafShape()
                .fill(gradient)
                .overlay(
                    Capsule().fill(spec.shade.opacity(0.35))
                        .frame(width: 0.8, height: heartH * 0.62)
                        .offset(y: heartH * 0.05)
                )
                .frame(width: w, height: heartH)
                .frame(maxHeight: .infinity, alignment: .top)
        }
    }

    private var frond: some View {
        ZStack {
            FernFrondShape(bend: spec.bend).fill(gradient)
            FernFrondShape(bend: spec.bend).stroke(spec.color, lineWidth: 0.4)
            FrondStem(bend: spec.bend).stroke(spec.shade, lineWidth: 0.9)
        }
    }

    // Thin stalk with a head (flower, fruit, spike) on top.
    private func stalked<Head: View>(head: Head, headHeight: CGFloat) -> some View {
        ZStack {
            Capsule()
                .fill(spec.shade.opacity(0.9))
                .frame(width: 1.2, height: max(1, l - headHeight * 0.4))
                .frame(maxHeight: .infinity, alignment: .bottom)
            head
                .frame(width: w, height: headHeight)
                .frame(maxHeight: .infinity, alignment: .top)
        }
    }

    private var spike: some View {
        Capsule()
            .fill(gradient)
            .overlay(
                VStack(spacing: 2) {
                    ForEach(0..<4, id: \.self) { _ in
                        Capsule().fill(Color.white.opacity(0.28)).frame(height: 0.8)
                    }
                }
                .padding(.horizontal, 1)
            )
    }

    private var bloom: some View {
        GeometryReader { proxy in
            let d = min(proxy.size.width, proxy.size.height)
            ZStack {
                ForEach(0..<9, id: \.self) { i in
                    Capsule()
                        .fill(spec.color)
                        .overlay(Capsule().stroke(spec.shade.opacity(0.35), lineWidth: 0.4))
                        .frame(width: d * 0.34, height: d * 0.5)
                        .offset(y: -d * 0.22)
                        .rotationEffect(.degrees(Double(i) * 40))
                }
                Circle().fill(spec.shade).frame(width: d * 0.36, height: d * 0.36)
            }
            .frame(width: d, height: d)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
    }

    private var spathe: some View {
        ZStack(alignment: .bottom) {
            LeafShape(bend: 0.0)
                .fill(LinearGradient(colors: [spec.color.mixed(with: spec.shade, amount: 0.25), spec.color],
                                     startPoint: .bottom, endPoint: .top))
                .overlay(LeafShape(bend: 0.0).stroke(spec.shade.opacity(0.25), lineWidth: 0.5))
            Capsule()
                .fill(spec.shade)
                .frame(width: w * 0.16, height: w * 0.62)
                .offset(y: -w * 0.1)
        }
    }

    private var fruit: some View {
        ZStack(alignment: .top) {
            Circle()
                .fill(RadialGradient(colors: [spec.color.lighter(0.25), spec.color, spec.shade],
                                     center: UnitPoint(x: 0.35, y: 0.3), startRadius: 0, endRadius: w * 0.7))
            Circle().fill(Color.white.opacity(0.55))
                .frame(width: w * 0.16, height: w * 0.16)
                .offset(x: -w * 0.2, y: w * 0.18)
            Capsule().fill(Color(hex: 0x4E8A38)).frame(width: w * 0.5, height: w * 0.12)
                .offset(y: w * 0.02)
        }
    }
}

private struct BandLines: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var p = Path()
        for i in 1...5 {
            let y = rect.minY + rect.height * CGFloat(i) / 6
            p.move(to: CGPoint(x: rect.minX, y: y + rect.height * 0.03))
            p.addQuadCurve(to: CGPoint(x: rect.maxX, y: y - rect.height * 0.01),
                           control: CGPoint(x: rect.midX, y: y + rect.height * 0.05))
        }
        return p
    }
}

private struct SpotDots: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var p = Path()
        let r = rect.width * 0.045
        let spots: [(CGFloat, CGFloat)] = [(0.4, 0.25), (0.6, 0.35), (0.42, 0.5), (0.58, 0.6), (0.45, 0.75), (0.55, 0.15)]
        for s in spots {
            p.addEllipse(in: CGRect(x: rect.minX + rect.width * s.0 - r, y: rect.minY + rect.height * s.1 - r,
                                    width: r * 2, height: r * 2))
        }
        return p
    }
}

// MARK: - One swaying leaf

private struct SwayingLeaf: View {
    let spec: LeafSpec
    let height: CGFloat
    let growth: Double
    let extra: Double
    let sway: Bool

    @State private var swing = false

    var body: some View {
        LeafGlyph(spec: spec, height: height)
            // posture (changes with plant status and animates smoothly)
            .rotationEffect(.degrees(spec.angle), anchor: .bottom)
            // growth in / new growth
            .modifier(GrowEffect(growth: growth, delay: spec.growthDelay, extra: extra))
            // idle breeze – a separate effect so it never fights with posture changes
            .rotationEffect(.degrees(sway ? (swing ? spec.swayAmp : -spec.swayAmp) : 0), anchor: .bottom)
            .animation(swayAnimation, value: swing)
            .onAppear { if sway { swing = true } }
    }

    private var swayAnimation: Animation? {
        guard sway else { return nil }
        return Animation.easeInOut(duration: spec.swayDuration)
            .repeatForever(autoreverses: true)
            .delay(spec.swayDelay)
    }
}

// MARK: - Leaves container

/// Renders every leaf of a plant with its own breeze, plus the "new growth" sprouting on recovering plants.
struct AnimatedLeavesView: View {
    let specs: [LeafSpec]
    let height: CGFloat
    let status: PlantStatus
    var growth: Double = 1

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var newGrowth: Double = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            ForEach(specs) { spec in
                SwayingLeaf(spec: spec, height: height, growth: growth,
                            extra: spec.isNew ? newGrowth : 1, sway: !reduceMotion)
            }
        }
        .task(id: status) { await restartNewGrowth() }
    }

    /// New leaves unfurl slowly on recovering plants, stay on healthy ones and retract when affected.
    @MainActor private func restartNewGrowth() async {
        if status == .affected {
            withAnimation(.easeInOut(duration: 1.2)) { newGrowth = 0 }
            return
        }
        if newGrowth >= 1 { return }
        try? await Task.sleep(nanoseconds: 700_000_000)
        withAnimation(.easeOut(duration: status == .recovering ? 4.5 : 2.0)) { newGrowth = 1 }
    }
}
