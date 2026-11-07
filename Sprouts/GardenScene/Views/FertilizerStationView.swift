import SwiftUI

/// The compost & fertilizer-making corner: slatted compost bin, mixing bucket, jars of liquid
/// fertilizer, scrap basket with banana peels, dry leaves, tools and a watering can.
/// A small overlay animates warm steam, rising bubbles and the stirring stick.
struct FertilizerStationView: View {
    static let binCenter = CGPoint(x: 85, y: 129)
    static let bucketTop = CGPoint(x: 73, y: 138.5)

    var body: some View {
        ZStack {
            SceneCanvas { c in FertilizerStationView.drawBack(&c) }
            StationLifeView()
            SceneCanvas { c in FertilizerStationView.drawFront(&c) }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Compost and fertilizer station with a compost bin, mixing bucket and fertilizer jars")
    }

    // MARK: Back layer (before animation)

    static func drawBack(_ c: inout GraphicsContext) {
        // trodden earth patch under the whole station
        c.fillEllipse(CGPoint(x: 78, y: 140), rx: 24, ry: 8.5, Palette.soil.lighter(0.1).opacity(0.38))
        c.fillEllipse(CGPoint(x: 78, y: 140), rx: 20, ry: 6.5, Palette.soil.lighter(0.2).opacity(0.25))

        drawLeafPile(&c, at: CGPoint(x: 60, y: 134))
        drawBin(&c)
        drawRake(&c)
        drawBucket(&c)
    }

    // MARK: Front layer (after animation)

    static func drawFront(_ c: inout GraphicsContext) {
        drawCrateAndJars(&c, at: CGPoint(x: 95, y: 143))
        drawBasket(&c, at: CGPoint(x: 82, y: 145.2))
        drawWateringCan(&c, at: CGPoint(x: 63, y: 144))
        // loose scraps on the ground
        let peel = BananaPeelShape().path(in: CGRect(x: 86.5, y: 145.4, width: 5, height: 2.4))
        c.fill(peel, with: .color(Color(hex: 0xF0D060)))
        c.stroke(peel, with: .color(Color(hex: 0xB8923A)), lineWidth: 0.25)
        // carrot
        c.fillPoly([CGPoint(x: 77.4, y: 140), CGPoint(x: 80.6, y: 141.2), CGPoint(x: 77.6, y: 141.7)], Color(hex: 0xE58B3A))
        c.fillEllipse(CGPoint(x: 77.2, y: 140.8), rx: 0.8, ry: 0.55, Color(hex: 0x6FA34A))
        // lettuce-leaf scrap
        c.fillEllipse(CGPoint(x: 69.5, y: 146), rx: 1.8, ry: 0.9, Color(hex: 0x9CC76A))
        c.fillEllipse(CGPoint(x: 69.2, y: 145.8), rx: 1.1, ry: 0.4, Color(hex: 0xC7DE96))
        SceneArt.tuft(&c, at: CGPoint(x: 99, y: 140), size: 2.2, seed: 41)
        SceneArt.tuft(&c, at: CGPoint(x: 57, y: 142), size: 2.0, seed: 42)
    }

    // MARK: Pieces

    private static func drawLeafPile(_ c: inout GraphicsContext, at p: CGPoint) {
        var rng = SeededRandom(66)
        c.fillEllipse(CGPoint(x: p.x + 0.6, y: p.y + 0.8), rx: 6.8, ry: 2.2, Color(hex: 0x3B2A1A, opacity: 0.16))
        let cols = [Color(hex: 0xD99A3E), Color(hex: 0xC4722F), Color(hex: 0xB45B2B), Color(hex: 0xE3B85C), Color(hex: 0x9A6A32)]
        for i in 0..<34 {
            let a = rng.range(0, .pi * 2), r = rng.cg(0, 5.4)
            let q = CGPoint(x: p.x + cos(a) * r, y: p.y - 1 + sin(a) * r * 0.36 - (1 - r / 5.4) * 1.8)
            let leaf = Path(ellipseIn: CGRect(x: -1.1, y: -0.45, width: 2.2, height: 0.9))
            var cc = c
            cc.translateBy(x: q.x, y: q.y)
            cc.rotate(by: .radians(rng.range(-1.2, 1.2) + Double(i % 3) * 0.3))
            cc.fill(leaf, with: .color(rng.pick(cols)))
        }
    }

    private static func drawBin(_ c: inout GraphicsContext) {
        let bin = IsoFaces(center: binCenter, width: 14, boxHeight: 8)
        c.softShadow(Path.polygon([bin.left[3], bin.left[2], bin.right[2],
                                   CGPoint(x: bin.right[1].x + 4, y: bin.right[1].y + 9),
                                   CGPoint(x: bin.right[1].x + 1, y: bin.right[1].y)]), blur: 1.3, opacity: 0.2)
        // back rim + compost heap
        c.fillPoly(bin.top, Palette.woodDark)
        c.fillPoly(bin.insetTop(0.86), Palette.soilDark)
        var rng = SeededRandom(8)
        for _ in 0..<16 {
            let a = rng.cg(-0.75, 0.75), b = rng.cg(-0.75, 0.75)
            let q = CGPoint(x: binCenter.x + (a - b) * 4.2, y: binCenter.y + (a + b) * 2.1 - 0.4)
            c.fillEllipse(q, rx: rng.cg(0.5, 1.2), ry: 0.4,
                          rng.pick([Palette.soil, Color(hex: 0x7A5A2E), Color(hex: 0x6E8B3D), Color(hex: 0xB8923A)]))
        }
        // slatted walls
        c.fillPoly(bin.left, top: Palette.woodLight, bottom: Palette.woodMid)
        c.fillPoly(bin.right, top: Palette.woodMid, bottom: Palette.woodDark.lighter(0.08))
        for f in [bin.left, bin.right] {
            for k in 1..<4 {
                let t = CGFloat(k) / 4
                c.strokeLine(lerp(f[0], f[3], t), lerp(f[1], f[2], t), Palette.soilDark.opacity(0.65), width: 0.45)
            }
        }
        c.strokeLine(bin.left[1], bin.left[2], Palette.woodDark, width: 0.9)
        c.strokeLine(bin.left[0], bin.left[3], Palette.woodLight.lighter(0.1), width: 0.8)
        c.strokeLine(bin.right[1], bin.right[2], Palette.woodDark.darker(0.2), width: 0.9)
        // front rim
        c.stroke(Path.polygon(bin.top), with: .color(Palette.woodLight), lineWidth: 0.7)
        // banana peels & scraps heaped on top
        let peel = BananaPeelShape().path(in: CGRect(x: binCenter.x - 3.2, y: binCenter.y - 1.6, width: 5.2, height: 2.6))
        c.fill(peel, with: .color(Color(hex: 0xF3D766)))
        c.stroke(peel, with: .color(Color(hex: 0xA97F2C)), lineWidth: 0.3)
        c.fillEllipse(CGPoint(x: binCenter.x + 2.6, y: binCenter.y - 0.4), rx: 1.7, ry: 0.8, Color(hex: 0x86B25A))
        c.fillEllipse(CGPoint(x: binCenter.x + 1.2, y: binCenter.y + 0.6), rx: 1.0, ry: 0.6, Color(hex: 0xE58B3A))
        c.fillEllipse(CGPoint(x: binCenter.x - 1.8, y: binCenter.y + 0.9), rx: 1.2, ry: 0.5, Color(hex: 0xD99A3E))
    }

    private static func drawRake(_ c: inout GraphicsContext) {
        let base = CGPoint(x: 77.4, y: 135.5), tip = CGPoint(x: 80.4, y: 122.5)
        c.strokeLine(base, tip, Palette.woodMid, width: 0.8)
        c.strokeLine(CGPoint(x: base.x - 0.2, y: base.y), CGPoint(x: tip.x - 0.2, y: tip.y), Palette.woodLight, width: 0.25)
        // head
        c.strokeLine(CGPoint(x: base.x - 2.3, y: base.y + 0.2), CGPoint(x: base.x + 1.7, y: base.y - 0.2), Palette.stone.darker(0.3), width: 0.6)
        for i in 0..<5 {
            let x = base.x - 2.0 + CGFloat(i) * 0.95
            c.strokeLine(CGPoint(x: x, y: base.y), CGPoint(x: x, y: base.y + 1.1), Palette.stone.darker(0.3), width: 0.3)
        }
        // trowel stuck in the soil
        c.strokeLine(CGPoint(x: 90.6, y: 137.2), CGPoint(x: 91.2, y: 134.2), Palette.woodMid, width: 0.8)
        c.fillPoly([CGPoint(x: 90.2, y: 137.1), CGPoint(x: 91.2, y: 137.3), CGPoint(x: 90.8, y: 139.4)], Palette.stone)
    }

    private static func drawBucket(_ c: inout GraphicsContext) {
        let t = bucketTop
        c.fillEllipse(CGPoint(x: t.x + 0.8, y: t.y + 6.9), rx: 5.2, ry: 1.3, Color(hex: 0x3B2A1A, opacity: 0.2))
        let body = Path.polygon([CGPoint(x: t.x - 4.2, y: t.y), CGPoint(x: t.x + 4.2, y: t.y),
                                 CGPoint(x: t.x + 3.4, y: t.y + 6.4), CGPoint(x: t.x - 3.4, y: t.y + 6.4)])
        c.fill(body, with: .linearGradient(Gradient(colors: [Color(hex: 0x8DA7A0), Color(hex: 0x5F7C77)]),
                                           startPoint: CGPoint(x: t.x - 4, y: t.y), endPoint: CGPoint(x: t.x + 4, y: t.y)))
        c.fillEllipse(CGPoint(x: t.x, y: t.y + 6.4), rx: 3.4, ry: 0.9, Color(hex: 0x5F7C77))
        c.fillEllipse(CGPoint(x: t.x, y: t.y), rx: 4.2, ry: 1.7, Color(hex: 0xA9C0BA))
        c.fillEllipse(CGPoint(x: t.x, y: t.y + 0.15), rx: 3.7, ry: 1.4, Color(hex: 0x6A5A2E))    // liquid fertilizer
        // hoops
        c.strokeLine(CGPoint(x: t.x - 3.9, y: t.y + 2.2), CGPoint(x: t.x + 3.9, y: t.y + 2.2), Color.white.opacity(0.25), width: 0.4)
        c.strokeLine(CGPoint(x: t.x - 3.6, y: t.y + 4.4), CGPoint(x: t.x + 3.6, y: t.y + 4.4), Color.black.opacity(0.15), width: 0.4)
        // handle
        var h = Path()
        h.move(to: CGPoint(x: t.x - 4.1, y: t.y + 0.4))
        h.addQuadCurve(to: CGPoint(x: t.x + 4.1, y: t.y + 0.4), control: CGPoint(x: t.x, y: t.y - 6.5))
        c.stroke(h, with: .color(Palette.woodDark.opacity(0.8)), style: StrokeStyle(lineWidth: 0.45, lineCap: .round))
    }

    private static func drawCrateAndJars(_ c: inout GraphicsContext, at p: CGPoint) {
        let crate = IsoFaces(center: p, width: 9, boxHeight: 3)
        c.softShadow(Path.polygon([crate.left[3], crate.left[2], crate.right[2],
                                   CGPoint(x: crate.right[1].x + 2, y: crate.right[1].y + 3.8)]), blur: 1, opacity: 0.2)
        c.fillPoly(crate.left, Palette.woodLight)
        c.fillPoly(crate.right, Palette.woodMid)
        c.fillPoly(crate.top, Palette.woodLight.lighter(0.1))
        c.strokeLine(lerp(crate.left[0], crate.left[3], 0.5), lerp(crate.left[1], crate.left[2], 0.5), Palette.woodDark.opacity(0.4), width: 0.3)

        let jars: [(CGPoint, Color, CGFloat)] = [
            (CGPoint(x: p.x - 2.6, y: p.y - 0.2), Color(hex: 0xC99436), 1.0),   // amber brew
            (CGPoint(x: p.x + 0.2, y: p.y + 1.1), Color(hex: 0x86A862), 1.1),   // green tea compost
            (CGPoint(x: p.x + 2.8, y: p.y - 0.1), Color(hex: 0xE7D6A4), 0.9)    // pale banana-peel mix
        ]
        for (jp, col, s) in jars {
            let w: CGFloat = 3.0 * s, h: CGFloat = 4.4 * s
            let body = Path(roundedRect: CGRect(x: jp.x - w / 2, y: jp.y - h, width: w, height: h), cornerRadius: 0.8)
            c.fill(body, with: .color(Color(hex: 0xE9F2EE, opacity: 0.55)))
            c.fill(Path(roundedRect: CGRect(x: jp.x - w / 2 + 0.25, y: jp.y - h * 0.72, width: w - 0.5, height: h * 0.68), cornerRadius: 0.6),
                   with: .color(col.opacity(0.9)))
            c.stroke(body, with: .color(Color.white.opacity(0.7)), lineWidth: 0.25)
            c.fill(Path(roundedRect: CGRect(x: jp.x - w * 0.36, y: jp.y - h - 0.7, width: w * 0.72, height: 0.9), cornerRadius: 0.3),
                   with: .color(Palette.woodMid))
            // paper label with a tiny leaf
            c.fill(Path(roundedRect: CGRect(x: jp.x - w * 0.34, y: jp.y - h * 0.5, width: w * 0.68, height: h * 0.3), cornerRadius: 0.2),
                   with: .color(Palette.cream))
            c.fillEllipse(CGPoint(x: jp.x, y: jp.y - h * 0.35), rx: 0.45, ry: 0.25, Color(hex: 0x6FA34A))
            c.fillEllipse(CGPoint(x: jp.x - w * 0.25, y: jp.y - h * 0.8), rx: 0.2, ry: 0.9, Color.white.opacity(0.6))
        }
    }

    private static func drawBasket(_ c: inout GraphicsContext, at p: CGPoint) {
        c.fillEllipse(CGPoint(x: p.x + 0.6, y: p.y + 0.5), rx: 5.2, ry: 1.1, Color(hex: 0x3B2A1A, opacity: 0.18))
        // scraps peeking from the top
        c.fillEllipse(CGPoint(x: p.x - 1.4, y: p.y - 4.6), rx: 1.7, ry: 1.0, Color(hex: 0x86B25A))
        c.fillEllipse(CGPoint(x: p.x + 1.8, y: p.y - 4.4), rx: 1.5, ry: 0.9, Color(hex: 0xE58B3A))
        let peel = BananaPeelShape().path(in: CGRect(x: p.x - 2.5, y: p.y - 5.9, width: 4.6, height: 2.6))
        c.fill(peel, with: .color(Color(hex: 0xF3D766)))
        // wicker body
        let body = Path.polygon([CGPoint(x: p.x - 4.5, y: p.y - 4.2), CGPoint(x: p.x + 4.5, y: p.y - 4.2),
                                 CGPoint(x: p.x + 3.4, y: p.y), CGPoint(x: p.x - 3.4, y: p.y)])
        c.fill(body, with: .linearGradient(Gradient(colors: [Color(hex: 0xD9B36E), Color(hex: 0xB58A48)]),
                                           startPoint: CGPoint(x: p.x, y: p.y - 4), endPoint: CGPoint(x: p.x, y: p.y)))
        for k in 1..<4 {
            let y = p.y - 4.2 + CGFloat(k) * 1.0
            c.strokeLine(CGPoint(x: p.x - 4.4 + CGFloat(k) * 0.28, y: y), CGPoint(x: p.x + 4.4 - CGFloat(k) * 0.28, y: y),
                         Palette.woodDark.opacity(0.45), width: 0.3)
        }
        for k in -2...2 {
            c.strokeLine(CGPoint(x: p.x + CGFloat(k) * 1.5, y: p.y - 4.2), CGPoint(x: p.x + CGFloat(k) * 1.2, y: p.y),
                         Palette.woodDark.opacity(0.25), width: 0.25)
        }
        c.fillEllipse(CGPoint(x: p.x, y: p.y - 4.2), rx: 4.5, ry: 0.5, Color(hex: 0xE6C688))
    }

    private static func drawWateringCan(_ c: inout GraphicsContext, at p: CGPoint) {
        c.fillEllipse(CGPoint(x: p.x + 0.5, y: p.y + 0.3), rx: 4.6, ry: 1, Color(hex: 0x3B2A1A, opacity: 0.18))
        // spout
        var spout = Path()
        spout.move(to: CGPoint(x: p.x - 2.6, y: p.y - 1.6))
        spout.addLine(to: CGPoint(x: p.x - 6.8, y: p.y - 5.6))
        c.stroke(spout, with: .color(Color(hex: 0x7C9C8F)), style: StrokeStyle(lineWidth: 1, lineCap: .round))
        c.fillEllipse(CGPoint(x: p.x - 7, y: p.y - 5.8), rx: 1.1, ry: 0.6, Color(hex: 0x9DB5AA))
        // body
        c.fill(Path(roundedRect: CGRect(x: p.x - 3.4, y: p.y - 5.4, width: 6.8, height: 5.4), cornerRadius: 0.9),
               with: .linearGradient(Gradient(colors: [Color(hex: 0xA4BDB2), Color(hex: 0x6F8D82)]),
                                     startPoint: CGPoint(x: p.x - 3.4, y: p.y), endPoint: CGPoint(x: p.x + 3.4, y: p.y)))
        c.fillEllipse(CGPoint(x: p.x, y: p.y - 5.4), rx: 3.4, ry: 0.8, Color(hex: 0xC5D9CF))
        c.fillEllipse(CGPoint(x: p.x, y: p.y - 5.4), rx: 2.7, ry: 0.55, Color(hex: 0x4E6B63))
        c.strokeLine(CGPoint(x: p.x - 2.2, y: p.y - 4.4), CGPoint(x: p.x - 2.2, y: p.y - 0.8), Color.white.opacity(0.4), width: 0.5)
        // handle
        var h = Path()
        h.move(to: CGPoint(x: p.x + 3.2, y: p.y - 5.1))
        h.addQuadCurve(to: CGPoint(x: p.x + 3.2, y: p.y - 0.7), control: CGPoint(x: p.x + 7, y: p.y - 3))
        c.stroke(h, with: .color(Color(hex: 0x6F8D82)), style: StrokeStyle(lineWidth: 0.7, lineCap: .round))
    }
}

// MARK: - Animated life (steam, bubbles, stirring)

struct StationLifeView: View {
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
                SceneCanvas { c in StationLifeView.draw(&c, time: time) }
            }
            .allowsHitTesting(false)
        } else {
            SceneCanvas { c in StationLifeView.draw(&c, time: 2) }.allowsHitTesting(false)
        }
    }

    static func draw(_ c: inout GraphicsContext, time: Double) {
        let bin = FertilizerStationView.binCenter
        // warm steam rising from the compost
        for i in 0..<5 {
            let t = (time / 5 + Double(i) / 5).truncatingRemainder(dividingBy: 1)
            let x = bin.x - 3 + CGFloat(i) * 1.6 + CGFloat(sin(t * 6 + Double(i) * 1.7)) * 1.1
            let y = bin.y - 1.5 - CGFloat(t) * 11
            let r = 0.9 + CGFloat(t) * 1.8
            c.fillEllipse(CGPoint(x: x, y: y), rx: r, ry: r * 0.8, Color.white.opacity(0.32 * (1 - t) * min(1, t * 5)))
        }

        // fertilizer bucket: bubbles popping at the surface + a stirring stick
        let b = FertilizerStationView.bucketTop
        for i in 0..<4 {
            let t = (time / 2.6 + Double(i) * 0.27).truncatingRemainder(dividingBy: 1)
            let bx = b.x - 2.2 + CGFloat(i) * 1.5
            let by = b.y + 0.4 - CGFloat(t) * 1.3
            let r = 0.25 + CGFloat(t) * 0.35
            c.fillEllipse(CGPoint(x: bx, y: by), rx: r, ry: r * 0.8, Color(hex: 0xD8C58A, opacity: 0.8 * (1 - t * 0.5)))
        }
        let a = time * 0.9
        let tipX = b.x + CGFloat(cos(a)) * 1.9, tipY = b.y + 0.2 + CGFloat(sin(a)) * 0.6
        // ripple ring around the stick
        c.stroke(Path(ellipseIn: CGRect(x: tipX - 1.2, y: tipY - 0.45, width: 2.4, height: 0.9)),
                 with: .color(Color.white.opacity(0.4)), lineWidth: 0.25)
        let top = CGPoint(x: b.x + 5.2 + CGFloat(cos(a)) * 0.5, y: b.y - 8.6)
        c.strokeLine(CGPoint(x: tipX, y: tipY), top, Palette.woodMid, width: 0.75)
        c.strokeLine(CGPoint(x: tipX, y: tipY), top, Palette.woodLight.opacity(0.7), width: 0.25)
    }
}
