import SwiftUI

// MARK: - Backdrop (sky, hills, ground, trees, pond) — sits behind everything

struct GardenBackdropView: View {
    let unit: CGFloat

    var body: some View {
        ZStack(alignment: .topLeading) {
            SceneCanvas { c in GardenBackdropView.drawSkyAndGround(&c) }
            SunlightView()
            CloudsView()
            SceneCanvas { c in GardenBackdropView.drawHills(&c) }

            // Trees: sway in place at trunk, then pin with position (after sway).
            treeLayer(base: CGPoint(x: 6, y: 52), height: 27, seed: 3, phase: 0.0)
            treeLayer(base: CGPoint(x: 66, y: 46), height: 22, seed: 9, phase: 1.1)
            treeLayer(base: CGPoint(x: 84, y: 47), height: 31, seed: 5, phase: 0.5)
            treeLayer(base: CGPoint(x: 95, y: 63), height: 25, seed: 14, phase: 1.7, blossom: true)

            SceneCanvas { c in GardenBackdropView.drawGroundDetail(&c) }
            PondView()
        }
        .frame(
            width: GardenLayout.sceneWidth * unit,
            height: GardenLayout.sceneHeight * unit,
            alignment: .topLeading
        )
        .accessibilityHidden(true)
    }

    /// Local tree art, pivoted at the trunk, placed in scene coordinates.
    private func treeLayer(
        base: CGPoint,
        height: CGFloat,
        seed: UInt64,
        phase: Double,
        blossom: Bool = false
    ) -> some View {
        let hPts = height * unit
        let wPts = height * 0.9 * unit
        return Canvas { context, size in
            let k = size.height / max(height, 0.001)
            var ctx = context
            ctx.scaleBy(x: k, y: k)
            let localBase = CGPoint(x: (size.width / k) * 0.5, y: height)
            SceneArt.tree(
                &ctx,
                base: localBase,
                height: height,
                seed: seed,
                blossom: blossom
            )
        }
        .frame(width: wPts, height: hPts, alignment: .bottom)
        .sway(degrees: 0.9, duration: 5.2 + phase, phase: phase, anchor: .bottom)
        // Position last so rotation stays local and the trunk stays planted.
        .position(x: base.x * unit, y: base.y * unit - hPts * 0.5)
    }

    // MARK: Painted layers

    static func drawSkyAndGround(_ c: inout GraphicsContext) {
        c.fill(Path(CGRect(x: -2, y: -2, width: 104, height: 50)),
               with: .linearGradient(Gradient(colors: [Palette.skyTop, Palette.skyBottom]),
                                     startPoint: CGPoint(x: 0, y: 0), endPoint: CGPoint(x: 0, y: 40)))
        // ground
        c.fill(Path(CGRect(x: -2, y: 34, width: 104, height: 118)),
               with: .linearGradient(Gradient(colors: [Palette.grassLight, Palette.grassMid]),
                                     startPoint: CGPoint(x: 0, y: 34), endPoint: CGPoint(x: 0, y: 150)))
    }

    static func drawHills(_ c: inout GraphicsContext) {
        c.fill(HillShape(amplitude: 0.2, cycles: 1.3, phase: 0.1).path(in: CGRect(x: -2, y: 24, width: 104, height: 18)),
               with: .linearGradient(Gradient(colors: [Palette.hillFar, Palette.hillFar.mixed(with: Palette.grassLight, amount: 0.6)]),
                                     startPoint: CGPoint(x: 0, y: 24), endPoint: CGPoint(x: 0, y: 42)))
        c.fill(HillShape(amplitude: 0.22, cycles: 1.1, phase: 0.55).path(in: CGRect(x: -2, y: 32, width: 104, height: 16)),
               with: .linearGradient(Gradient(colors: [Palette.hillNear, Palette.grassLight]),
                                     startPoint: CGPoint(x: 0, y: 32), endPoint: CGPoint(x: 0, y: 48)))
    }

    /// Free spots for decoration (outside beds, cottage, path, pond and station).
    static func isFree(_ p: CGPoint) -> Bool {
        if p.y < 58 && p.x < 62 { return false }
        for b in GardenLayout.beds {
            if abs(p.x - b.center.x) < b.width / 2 + 3 && p.y > b.center.y - 12 && p.y < b.center.y + b.boxHeight + 6 { return false }
        }
        if p.x > 44 && p.x < 58 && p.y > 58 && p.y < 128 { return false }
        if p.x > 58 && p.y > 118 && p.y < 150 && p.x < 100 { return false }
        if p.x > 10 && p.x < 38 && p.y > 125 { return false }
        return true
    }

    static func drawGroundDetail(_ c: inout GraphicsContext) {
        var rng = SeededRandom(2024)
        // soft sun patches and shade variation on the lawn
        for _ in 0..<14 {
            let p = CGPoint(x: rng.cg(0, 100), y: rng.cg(52, 148))
            c.fillEllipse(p, rx: rng.cg(6, 14), ry: rng.cg(1.8, 4), Palette.grassLight.opacity(0.35))
        }
        for _ in 0..<10 {
            let p = CGPoint(x: rng.cg(0, 100), y: rng.cg(52, 148))
            c.fillEllipse(p, rx: rng.cg(6, 12), ry: rng.cg(1.5, 3), Palette.grassDark.opacity(0.22))
        }
        var placed = 0, tries = 0
        while placed < 46 && tries < 400 {
            tries += 1
            let p = CGPoint(x: rng.cg(1, 99), y: rng.cg(52, 146))
            guard isFree(p) else { continue }
            SceneArt.tuft(&c, at: p, size: rng.cg(1.4, 2.6), seed: UInt64(placed) + 100)
            placed += 1
        }
        // stones
        for p in [CGPoint(x: 8, y: 92), CGPoint(x: 9.5, y: 94), CGPoint(x: 94, y: 100), CGPoint(x: 57, y: 127),
                  CGPoint(x: 42, y: 118.5), CGPoint(x: 97, y: 120)] {
            SceneArt.stone(&c, at: p, size: 2.4)
        }
    }
}

// MARK: - Sunlight (glow + light beam, both very slow)

struct SunlightView: View {
    /// Sun stays fixed — no pulse / travel animation.
    var body: some View {
        GeometryReader { geo in
            let u = geo.size.width / GardenLayout.sceneWidth
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.white.opacity(0.9),
                                Palette.sun,
                                Palette.sun.opacity(0)
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 15 * u
                        )
                    )
                    .frame(width: 30 * u, height: 30 * u)
                    .opacity(0.95)
                    .position(x: 84 * u, y: 9 * u)

                Path { path in
                    path.move(to: CGPoint(x: 84 * u, y: 6 * u))
                    path.addLine(to: CGPoint(x: 100 * u, y: 8 * u))
                    path.addLine(to: CGPoint(x: 58 * u, y: 150 * u))
                    path.addLine(to: CGPoint(x: 10 * u, y: 150 * u))
                    path.closeSubpath()
                }
                .fill(
                    LinearGradient(
                        colors: [Palette.sun.opacity(0.2), Palette.sun.opacity(0)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .blendMode(.plusLighter)
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Clouds

struct CloudsView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.gardenAnimates) private var gardenAnimates
    @Environment(\.gardenAmbientPaused) private var gardenAmbientPaused

    private var motionAllowed: Bool {
        GardenMotion.allowed(animates: gardenAnimates, paused: gardenAmbientPaused, reduceMotion: reduceMotion)
    }

    private let clouds: [(y: CGFloat, w: CGFloat, speed: Double, offset: Double, alpha: Double)] = [
        (6, 22, 0.35, 0.00, 0.95),
        (15, 16, 0.22, 0.45, 0.8),
        (3, 13, 0.16, 0.78, 0.7)
    ]

    var body: some View {
        GeometryReader { geo in
            let u = geo.size.width / GardenLayout.sceneWidth
            if motionAllowed {
                TimelineView(.animation(minimumInterval: 1.0 / 8.0)) { tl in
                    cloudStack(u: u, time: tl.date.timeIntervalSinceReferenceDate)
                }
            } else {
                cloudStack(u: u, time: 0)
            }
        }
        .allowsHitTesting(false)
    }

    private func cloudStack(u: CGFloat, time: Double) -> some View {
        ZStack(alignment: .topLeading) {
            ForEach(Array(clouds.enumerated()), id: \.offset) { _, cl in
                let span = 140.0
                // Slower drift — ~3–5 minutes to cross the sky.
                let t = (time * cl.speed / 36 + cl.offset).truncatingRemainder(dividingBy: 1)
                let x = CGFloat(t * span) - 30
                CloudShape()
                    .fill(Palette.cloud.opacity(cl.alpha))
                    .frame(width: cl.w * u, height: cl.w * 0.5 * u)
                    .shadow(color: Palette.peach.opacity(0.35), radius: 1.5 * u, x: 0, y: 1 * u)
                    .offset(x: x * u, y: cl.y * u)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

// MARK: - Pond (gently shimmering water)

struct PondView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.gardenAnimates) private var gardenAnimates
    @Environment(\.gardenAmbientPaused) private var gardenAmbientPaused
    static let center = CGPoint(x: 23, y: 135)

    private var motionAllowed: Bool {
        GardenMotion.allowed(animates: gardenAnimates, paused: gardenAmbientPaused, reduceMotion: reduceMotion)
    }

    var body: some View {
        ZStack {
            SceneCanvas { c in PondView.drawBank(&c) }
            if motionAllowed {
                TimelineView(.animation(minimumInterval: 1.0 / 8.0)) { tl in
                    let time = tl.date.timeIntervalSinceReferenceDate
                    SceneCanvas { c in PondView.drawWater(&c, time: time) }
                }
            } else {
                SceneCanvas { c in PondView.drawWater(&c, time: 1) }
            }
            SceneCanvas { c in PondView.drawReeds(&c) }
        }
    }

    static func drawBank(_ c: inout GraphicsContext) {
        let p = center
        c.fillEllipse(CGPoint(x: p.x + 0.5, y: p.y + 1), rx: 14.6, ry: 6.8, Palette.soil.opacity(0.55))
        c.fillEllipse(p, rx: 14, ry: 6.2, Palette.sandDark)
        // pebble rim
        var rng = SeededRandom(19)
        for i in 0..<26 {
            let a = Double(i) / 26 * .pi * 2
            let q = CGPoint(x: p.x + CGFloat(cos(a)) * 14.1, y: p.y + CGFloat(sin(a)) * 6.3)
            c.fillEllipse(q, rx: rng.cg(0.7, 1.3), ry: rng.cg(0.45, 0.8), rng.pick([Palette.stone, Palette.stone.lighter(0.15), Palette.sand]))
        }
    }

    static func drawWater(_ c: inout GraphicsContext, time: Double) {
        let p = center
        let area = Path(ellipseIn: CGRect(x: p.x - 12.6, y: p.y - 5.2, width: 25.2, height: 10.4))
        c.fill(area, with: .linearGradient(Gradient(colors: [Color(hex: 0x9CCBC4), Color(hex: 0x5E9E9B)]),
                                           startPoint: CGPoint(x: p.x, y: p.y - 5), endPoint: CGPoint(x: p.x, y: p.y + 5)))
        c.drawLayer { layer in
            layer.clip(to: area)
            // sky reflection streak
            layer.fillEllipse(CGPoint(x: p.x - 4, y: p.y - 2.4), rx: 6, ry: 1.2, Color.white.opacity(0.22))
            // slow ripples
            for i in 0..<4 {
                let t = (time / 4 + Double(i) * 0.25).truncatingRemainder(dividingBy: 1)
                let cx = p.x + CGFloat(sin(Double(i) * 2.1)) * 6
                let cy = p.y + CGFloat(cos(Double(i) * 1.7)) * 2
                let r = CGFloat(t) * 5
                layer.stroke(Path(ellipseIn: CGRect(x: cx - r, y: cy - r * 0.42, width: r * 2, height: r * 0.84)),
                             with: .color(Color.white.opacity(0.5 * (1 - t))), lineWidth: 0.3)
            }
            // glints
            for i in 0..<7 {
                let gx = p.x - 9 + CGFloat(i) * 3 + CGFloat(sin(time * 0.8 + Double(i))) * 0.8
                let gy = p.y - 2 + CGFloat(i % 3) * 2 + CGFloat(cos(time * 0.6 + Double(i))) * 0.3
                layer.strokeLine(CGPoint(x: gx, y: gy), CGPoint(x: gx + 1.5, y: gy), Color.white.opacity(0.5), width: 0.3)
            }
        }
        // lily pads bobbing
        let pads: [(CGFloat, CGFloat, CGFloat)] = [(-4, 1.5, 2.2), (3.5, -1.2, 1.8), (6.5, 2.2, 1.4)]
        for (i, pad) in pads.enumerated() {
            let bob = CGFloat(sin(time * 0.9 + Double(i) * 1.6)) * 0.12
            let q = CGPoint(x: p.x + pad.0, y: p.y + pad.1 + bob)
            c.fillEllipse(q, rx: pad.2, ry: pad.2 * 0.45, Color(hex: 0x6FA34A))
            c.fillEllipse(CGPoint(x: q.x - 0.2, y: q.y - 0.1), rx: pad.2 * 0.7, ry: pad.2 * 0.28, Color(hex: 0x8CC25E))
        }
        c.fillEllipse(CGPoint(x: p.x - 3.4, y: p.y + 1.1), rx: 0.7, ry: 0.5, Palette.peach)
        c.fillEllipse(CGPoint(x: p.x - 3.4, y: p.y + 1.0), rx: 0.3, ry: 0.25, Palette.sun)
    }

    static func drawReeds(_ c: inout GraphicsContext) {
        var rng = SeededRandom(23)
        let p = center
        for i in 0..<9 {
            let x = p.x + 8 + CGFloat(i) * 0.7 + rng.cg(-0.4, 0.4)
            let y = p.y - 3.5 + rng.cg(0, 1.6)
            let h = rng.cg(4, 8)
            var path = Path()
            path.move(to: CGPoint(x: x, y: y))
            path.addQuadCurve(to: CGPoint(x: x + rng.cg(-1.3, 1.3), y: y - h), control: CGPoint(x: x + 0.3, y: y - h * 0.5))
            c.stroke(path, with: .color(Color(hex: 0x5B8C45)), style: StrokeStyle(lineWidth: 0.5, lineCap: .round))
            if i % 3 == 0 {
                c.fillEllipse(CGPoint(x: x + 0.2, y: y - h), rx: 0.4, ry: 1.0, Palette.woodMid)
            }
        }
    }
}

// MARK: - Foreground (fences, hedges, wild flowers) — above the beds but only at the margins

struct GardenForegroundView: View {
    let unit: CGFloat

    private let flowers: [(x: CGFloat, y: CGFloat, color: UInt32, phase: Double)] = [
        (14, 66, 0xF4B996, 0.0), (18.5, 69, 0xFBF3E0, 0.6), (23, 66.5, 0xE88B8B, 1.1),
        (29, 69, 0xF2D16B, 1.7), (33, 65.5, 0xF4B996, 0.3),
        (60, 68, 0xE88B8B, 0.9), (66, 70.5, 0xFBF3E0, 0.2), (72, 67, 0xF2D16B, 1.4),
        (79, 70, 0xF4B996, 0.7), (86, 67.5, 0xC9A7E0, 1.2), (92, 70, 0xFBF3E0, 1.9),
        (45.5, 96.5, 0xF2D16B, 0.5), (55, 96.5, 0xE88B8B, 1.5), (46, 140, 0xFBF3E0, 0.8),
        (51, 143, 0xF4B996, 0.1), (56, 141, 0xC9A7E0, 1.3), (7, 106, 0xF2D16B, 1.0), (96, 108, 0xE88B8B, 0.4)
    ]

    var body: some View {
        ZStack {
            SceneCanvas { c in GardenForegroundView.drawMargins(&c) }
            ForEach(Array(flowers.enumerated()), id: \.offset) { _, f in
                SwayingFlower(color: Color(hex: f.color), height: 6.2 * unit, phase: f.phase)
                    .position(x: f.x * unit, y: (f.y - 3.1) * unit)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    static func drawMargins(_ c: inout GraphicsContext) {
        // hedges at the edges
        SceneArt.bush(&c, base: CGPoint(x: 4, y: 90), width: 9, seed: 71, flowers: Palette.peach)
        SceneArt.bush(&c, base: CGPoint(x: 97, y: 88), width: 9, seed: 72, flowers: Color(hex: 0xF4E7B8))
        SceneArt.bush(&c, base: CGPoint(x: 3.5, y: 124), width: 8, seed: 73)
        SceneArt.bush(&c, base: CGPoint(x: 97, y: 112), width: 8, seed: 74, flowers: Color(hex: 0xE88B8B))
        // picket fences: left side, right side and the front with a gate gap for the path
        SceneArt.fence(&c, from: CGPoint(x: 1.2, y: 96), to: CGPoint(x: 1.2, y: 146), posts: 9, height: 4.2)
        SceneArt.fence(&c, from: CGPoint(x: 99, y: 120), to: CGPoint(x: 99, y: 146), posts: 6, height: 4.2)
        SceneArt.fence(&c, from: CGPoint(x: 1.2, y: 148), to: CGPoint(x: 44, y: 148), posts: 14, height: 4.2)
        SceneArt.fence(&c, from: CGPoint(x: 58, y: 148), to: CGPoint(x: 99, y: 148), posts: 14, height: 4.2)
    }
}
