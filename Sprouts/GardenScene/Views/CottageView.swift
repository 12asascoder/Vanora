import SwiftUI

/// The cottage: hand-drawn isometric walls, tiled gable roof, chimney, door, windows,
/// window boxes, ivy and foundation bushes. Chimney smoke drifts above it.
struct CottageView: View {
    // Shared geometry (scene units)
    static let center = CGPoint(x: 31, y: 38)
    static let wallWidth: CGFloat = 38
    static let wallHeight: CGFloat = 14
    static let roofHeight: CGFloat = 13

    var body: some View {
        ZStack {
            SceneCanvas { c in CottageView.draw(&c) }
            ChimneySmokeView()
        }
        .accessibilityHidden(true)
    }

    // MARK: Drawing

    private static func up(_ p: CGPoint, _ d: CGFloat) -> CGPoint { CGPoint(x: p.x, y: p.y - d) }
    private static func mid(_ a: CGPoint, _ b: CGPoint) -> CGPoint { lerp(a, b, 0.5) }

    static func draw(_ c: inout GraphicsContext) {
        let box = IsoFaces(center: center, width: wallWidth, boxHeight: wallHeight)
        let t = box.top[0], r = box.top[1], b = box.top[2], l = box.top[3]

        // Cast shadow on the grass (to the right / front)
        c.softShadow(Path.polygon([
            CGPoint(x: l.x + 2, y: l.y + wallHeight), CGPoint(x: b.x, y: b.y + wallHeight + 2),
            CGPoint(x: r.x + 7, y: r.y + wallHeight + 4), CGPoint(x: r.x + 6, y: r.y + 1)
        ]), blur: 2, opacity: 0.22)

        // Stone foundation strip
        c.fillPoly([CGPoint(x: l.x, y: l.y + wallHeight - 1.6), CGPoint(x: b.x, y: b.y + wallHeight - 1.6),
                    CGPoint(x: b.x, y: b.y + wallHeight + 0.4), CGPoint(x: l.x, y: l.y + wallHeight + 0.4)],
                   Palette.stone.darker(0.1))
        c.fillPoly([CGPoint(x: b.x, y: b.y + wallHeight - 1.6), CGPoint(x: r.x, y: r.y + wallHeight - 1.6),
                    CGPoint(x: r.x, y: r.y + wallHeight + 0.4), CGPoint(x: b.x, y: b.y + wallHeight + 0.4)],
                   Palette.stone.darker(0.22))

        // Walls (cream plaster, left face lit, right face in soft shade)
        c.fillPoly(box.left, top: Palette.cream, bottom: Color(hex: 0xEFDDB8))
        c.fillPoly(box.right, top: Color(hex: 0xEBD7B0), bottom: Color(hex: 0xD9C197))
        // plaster texture
        var rng = SeededRandom(11)
        for _ in 0..<22 {
            let onLeft = rng.next() > 0.5
            let f = onLeft ? box.left : box.right
            let u = rng.cg(0.08, 0.92), v = rng.cg(0.1, 0.8)
            let p = lerp(lerp(f[0], f[1], u), lerp(f[3], f[2], u), v)
            c.fillEllipse(p, rx: rng.cg(0.4, 1.2), ry: 0.35, Palette.woodLight.opacity(0.14))
        }
        // timber corner post + beam
        c.strokeLine(CGPoint(x: b.x, y: b.y), CGPoint(x: b.x, y: b.y + wallHeight), Palette.woodMid, width: 0.9)
        c.strokeLine(CGPoint(x: l.x, y: l.y), CGPoint(x: l.x, y: l.y + wallHeight), Palette.woodMid, width: 0.7)
        c.strokeLine(CGPoint(x: r.x, y: r.y), CGPoint(x: r.x, y: r.y + wallHeight), Palette.woodDark.opacity(0.6), width: 0.7)

        let over: CGFloat = 1.12
        func scaled(_ p: CGPoint) -> CGPoint {
            CGPoint(x: center.x + (p.x - center.x) * over, y: center.y + (p.y - center.y) * over + 0.8)
        }
        let t2 = scaled(t), r2 = scaled(r), b2 = scaled(b), l2 = scaled(l)
        let ridgeA = up(mid(t2, l2), roofHeight)
        let ridgeB = up(mid(r2, b2), roofHeight)

        c.fillPoly([t2, r2, ridgeB, ridgeA], Palette.terracotta.darker(0.3))

        // Gable end (right face): triangle above the wall
        // gable wall triangle sits on the wall top edge b–r
        let gable = [b, r, up(mid(r, b), roofHeight - 1.2)]
        c.fillPoly(gable, Color(hex: 0xE6D1A6))
        c.stroke(Path.polygon(gable), with: .color(Palette.woodMid), lineWidth: 0.7)
        // round attic window
        let gc = lerp(gable[2], mid(b, r), 0.55)
        c.fillEllipse(gc, rx: 2.4, ry: 2.4, Palette.woodMid)
        c.fillEllipse(gc, rx: 1.8, ry: 1.8, Color(hex: 0xBFD8D4))
        c.fillEllipse(CGPoint(x: gc.x - 0.5, y: gc.y - 0.6), rx: 0.7, ry: 0.5, Color.white.opacity(0.7))
        c.strokeLine(CGPoint(x: gc.x - 1.8, y: gc.y), CGPoint(x: gc.x + 1.8, y: gc.y), Palette.woodMid, width: 0.35)
        c.strokeLine(CGPoint(x: gc.x, y: gc.y - 1.8), CGPoint(x: gc.x, y: gc.y + 1.8), Palette.woodMid, width: 0.35)

        // Door on the right face
        drawDoor(&c, box: box)
        // Windows
        drawWindow(&c, face: box.left, u: 0.27, v: 0.45, w: 0.26, h: 5.2)
        drawWindow(&c, face: box.left, u: 0.72, v: 0.45, w: 0.2, h: 5.2)
        drawWindow(&c, face: box.right, u: 0.76, v: 0.45, w: 0.2, h: 5.2)

        // Roof back slope peeking over (right of ridge), then front slope
        let front = [l2, b2, ridgeB, ridgeA]
        c.fillPoly(front, top: Palette.terracotta.lighter(0.12), bottom: Palette.terracotta)
        // eave shadow under the roof
        c.fillPoly([l2, b2, CGPoint(x: b2.x, y: b2.y + 1.6), CGPoint(x: l2.x, y: l2.y + 1.6)],
                   Color(hex: 0x3B2A1A, opacity: 0.18))
        // Tile rows (parallel to the eave) with offset joints
        let rows = 7
        for i in 1..<rows {
            let f = CGFloat(i) / CGFloat(rows)
            let pa = lerp(l2, ridgeA, f), pb = lerp(b2, ridgeB, f)
            c.strokeLine(pa, pb, Palette.terracotta.darker(0.28).opacity(0.7), width: 0.35)
            let cols = 9
            for j in 0..<cols {
                let s = (CGFloat(j) + (i % 2 == 0 ? 0.0 : 0.5)) / CGFloat(cols)
                let ppa = lerp(pa, pb, s)
                let nextRow = lerp(lerp(l2, ridgeA, f + 1 / CGFloat(rows)), lerp(b2, ridgeB, f + 1 / CGFloat(rows)), s)
                c.strokeLine(ppa, nextRow, Palette.terracotta.darker(0.25).opacity(0.35), width: 0.25)
            }
        }
        // sun-lit highlight on the slope
        c.fillPoly([lerp(l2, ridgeA, 0.55), lerp(b2, ridgeB, 0.55), lerp(b2, ridgeB, 0.75), lerp(l2, ridgeA, 0.75)],
                   Palette.peach.opacity(0.25))
        // ridge cap
        c.strokeLine(ridgeA, ridgeB, Palette.terracotta.darker(0.35), width: 1.2)
        // eave edge
        c.strokeLine(l2, b2, Palette.terracotta.darker(0.3), width: 0.9)
        // barge board on gable
        c.strokeLine(b2, ridgeB, Palette.woodMid, width: 0.9)
        c.strokeLine(r2, ridgeB, Palette.woodDark, width: 0.8)

        // Chimney (on the front slope near the ridge, left side)
        let cp = lerp(ridgeA, ridgeB, 0.22)
        let chim = IsoFaces(center: CGPoint(x: cp.x, y: cp.y + 3.2), width: 6, boxHeight: 8.5)
        let chimTop = chim.top.map { CGPoint(x: $0.x, y: $0.y - 3.0) }
        c.fillPoly([chimTop[3], chimTop[2], CGPoint(x: chimTop[2].x, y: chimTop[2].y + 8.5),
                    CGPoint(x: chimTop[3].x, y: chimTop[3].y + 8.5)], Color(hex: 0xC98A6A))
        c.fillPoly([chimTop[2], chimTop[1], CGPoint(x: chimTop[1].x, y: chimTop[1].y + 8.5),
                    CGPoint(x: chimTop[2].x, y: chimTop[2].y + 8.5)], Color(hex: 0xA96C50))
        // bricks
        for k in 1..<4 {
            let dy = CGFloat(k) * 2.1
            c.strokeLine(CGPoint(x: chimTop[3].x, y: chimTop[3].y + dy), CGPoint(x: chimTop[2].x, y: chimTop[2].y + dy),
                         Color.white.opacity(0.25), width: 0.25)
            c.strokeLine(CGPoint(x: chimTop[2].x, y: chimTop[2].y + dy), CGPoint(x: chimTop[1].x, y: chimTop[1].y + dy),
                         Color.black.opacity(0.18), width: 0.25)
        }
        c.fillPoly(chimTop, Palette.stone.darker(0.2))
        let cc = CGPoint(x: cp.x, y: cp.y + 0.2)
        c.fillPoly(chimTop.map { CGPoint(x: cc.x + ($0.x - cc.x) * 0.6, y: cc.y + ($0.y - cc.y) * 0.6) },
                   Palette.soilDark)

        // Window boxes with flowers (left face lower windows)
        drawWindowBox(&c, face: box.left, u: 0.27, v: 0.45, w: 0.26, h: 5.2, colors: [Palette.peach, Color(hex: 0xF2D16B)])
        drawWindowBox(&c, face: box.left, u: 0.72, v: 0.45, w: 0.2, h: 5.2, colors: [Color(hex: 0xE88B8B), Palette.cream])

        // Ivy climbing the left corner
        var ivy = SeededRandom(5)
        for i in 0..<16 {
            let f = CGFloat(i) / 15
            let p = CGPoint(x: l.x + 0.9 + ivy.cg(-0.7, 1.6), y: l.y + wallHeight - f * (wallHeight + 4))
            c.fillEllipse(p, rx: 1.1, ry: 0.8, ivy.pick([Color(hex: 0x5B8C45), Color(hex: 0x78A44F), Color(hex: 0x4A7A3C)]))
        }

        // Foundation bushes with flowers
        SceneArt.bush(&c, base: CGPoint(x: l.x + 2, y: l.y + wallHeight + 2.2), width: 8, seed: 31,
                      flowers: Palette.peach)
        SceneArt.bush(&c, base: CGPoint(x: r.x - 1, y: r.y + wallHeight + 1.6), width: 7, seed: 32,
                      flowers: Color(hex: 0xF4E7B8))
    }

    // MARK: Door

    private static func drawDoor(_ c: inout GraphicsContext, box: IsoFaces) {
        let f = box.right // b, r, r+h, b+h
        func fp(_ u: CGFloat, _ v: CGFloat) -> CGPoint {   // u along the face, v from the bottom (0) to the top (1)
            lerp(lerp(f[3], f[2], u), lerp(f[0], f[1], u), v)
        }
        let u0: CGFloat = 0.14, u1: CGFloat = 0.36
        let frame = [fp(u0 - 0.03, 0), fp(u1 + 0.03, 0), fp(u1 + 0.03, 0.88), fp(u0 - 0.03, 0.88)]
        c.fillPoly(frame, Palette.woodDark)
        let door = [fp(u0, 0), fp(u1, 0), fp(u1, 0.84), fp(u0, 0.84)]
        c.fillPoly(door, top: Color(hex: 0x6FA3A0), bottom: Color(hex: 0x4F807F))
        // planks
        for k in 1..<3 {
            let u = u0 + (u1 - u0) * CGFloat(k) / 3
            c.strokeLine(fp(u, 0.02), fp(u, 0.82), Color.black.opacity(0.18), width: 0.3)
        }
        // knob
        c.fillEllipse(fp(u1 - 0.03, 0.42), rx: 0.5, ry: 0.5, Palette.sun)
        // little round glass
        c.fillEllipse(fp((u0 + u1) / 2, 0.66), rx: 1.1, ry: 1.0, Color(hex: 0xCFE6E2))
        // doorstep
        let s0 = fp(u0 - 0.04, 0), s1 = fp(u1 + 0.04, 0)
        c.fillPoly([s0, s1, CGPoint(x: s1.x - 0.6, y: s1.y + 1.5), CGPoint(x: s0.x - 0.6, y: s0.y + 1.5)],
                   Palette.stone)
    }

    // MARK: Windows

    private static func facePoint(_ f: [CGPoint], _ u: CGFloat, _ v: CGFloat) -> CGPoint {
        lerp(lerp(f[3], f[2], u), lerp(f[0], f[1], u), v)
    }

    private static func drawWindow(_ c: inout GraphicsContext, face f: [CGPoint], u: CGFloat, v: CGFloat,
                                   w: CGFloat, h: CGFloat) {
        let half = w / 2
        let vh = h / wallHeight / 2
        let pts = { (du: CGFloat, dv: CGFloat) in facePoint(f, u + du, v + dv) }
        let outer = [pts(-half - 0.03, -vh - 0.04), pts(half + 0.03, -vh - 0.04),
                     pts(half + 0.03, vh + 0.04), pts(-half - 0.03, vh + 0.04)]
        c.fillPoly(outer, Palette.woodMid)
        let glass = [pts(-half, -vh), pts(half, -vh), pts(half, vh), pts(-half, vh)]
        c.fillPoly(glass, top: Color(hex: 0xCFE6E2), bottom: Color(hex: 0x9CC3C3))
        // warm light reflection
        c.fillPoly([pts(-half, vh), pts(-half * 0.2, vh), pts(half * 0.3, -vh), pts(-half * 0.1, -vh), pts(-half, 0)],
                   Color.white.opacity(0.35))
        // mullions
        c.strokeLine(pts(0, -vh), pts(0, vh), Palette.woodMid, width: 0.4)
        c.strokeLine(pts(-half, 0), pts(half, 0), Palette.woodMid, width: 0.4)
    }

    private static func drawWindowBox(_ c: inout GraphicsContext, face f: [CGPoint], u: CGFloat, v: CGFloat,
                                      w: CGFloat, h: CGFloat, colors: [Color]) {
        let half = w / 2 + 0.02
        let vBottom = v - h / wallHeight / 2 - 0.02
        let a = facePoint(f, u - half, vBottom), b = facePoint(f, u + half, vBottom)
        let drop: CGFloat = 1.6
        c.fillPoly([a, b, CGPoint(x: b.x, y: b.y + drop), CGPoint(x: a.x, y: a.y + drop)],
                   top: Palette.woodLight, bottom: Palette.woodMid)
        var rng = SeededRandom(UInt64(u * 100) + 3)
        for i in 0..<8 {
            let t = CGFloat(i) / 7
            let p = lerp(a, b, t)
            c.fillEllipse(CGPoint(x: p.x, y: p.y - 0.5 - rng.cg(0, 0.7)), rx: 0.75, ry: 0.65, Color(hex: 0x5B8C45))
            c.fillEllipse(CGPoint(x: p.x + rng.cg(-0.2, 0.2), y: p.y - 1.1 - rng.cg(0, 0.7)), rx: 0.65, ry: 0.65,
                          colors[i % colors.count])
        }
    }
}

// MARK: - Chimney smoke

/// Three soft puffs rise and fade in a loop. Only a tiny canvas redraws, at a low frame rate.
struct ChimneySmokeView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.gardenAnimates) private var gardenAnimates
    @Environment(\.gardenAmbientPaused) private var gardenAmbientPaused

    private var motionAllowed: Bool {
        GardenMotion.allowed(animates: gardenAnimates, paused: gardenAmbientPaused, reduceMotion: reduceMotion)
    }

    var body: some View {
        if motionAllowed {
            TimelineView(.animation(minimumInterval: 1.0 / 8.0)) { tl in
                let time = tl.date.timeIntervalSinceReferenceDate
                SceneCanvas { c in ChimneySmokeView.draw(&c, time: time) }
            }
        } else {
            SceneCanvas { c in ChimneySmokeView.draw(&c, time: 1.3) }
        }
    }

    static func draw(_ c: inout GraphicsContext, time: Double) {
        let origin = CGPoint(x: 22.7, y: 20.5)   // top of the chimney
        for i in 0..<4 {
            let t = (time / 6 + Double(i) / 4).truncatingRemainder(dividingBy: 1)
            let rise = CGFloat(t) * 15
            let drift = CGFloat(sin(t * 5 + Double(i))) * 1.2 + CGFloat(t) * 4.5
            let r = 1.3 + CGFloat(t) * 2.8
            let alpha = 0.55 * (1 - t) * min(1, t * 6)
            c.fillEllipse(CGPoint(x: origin.x + drift, y: origin.y - rise), rx: r, ry: r * 0.85,
                          Color.white.opacity(alpha))
        }
    }
}
