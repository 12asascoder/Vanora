import SwiftUI

/// A Canvas whose drawing coordinates are "scene units" (the scene is 100 wide × 150 tall).
/// Every scene layer uses it, so artwork scales uniformly on any iPhone.
struct SceneCanvas: View {
    var draw: (inout GraphicsContext) -> Void

    var body: some View {
        Canvas { context, size in
            let k = size.width / GardenLayout.sceneWidth
            context.scaleBy(x: k, y: k)
            draw(&context)
        }
    }
}

/// Reusable hand-built illustration helpers for scenery (trees, bushes, fences, stones, tufts).
enum SceneArt {

    static let leafGreens: [Color] = [
        Color(hex: 0x6F9A4B), Color(hex: 0x86AE5A), Color(hex: 0x5C8546), Color(hex: 0x9CBF68)
    ]

    // MARK: Tree

    static func tree(_ c: inout GraphicsContext, base: CGPoint, height h: CGFloat, seed: UInt64,
                     blossom: Bool = false) {
        var rng = SeededRandom(seed)
        // ground shadow
        c.fillEllipse(CGPoint(x: base.x + h * 0.08, y: base.y + h * 0.01), rx: h * 0.3, ry: h * 0.06,
                      Color(hex: 0x3B2A1A, opacity: 0.16))
        // trunk
        let tw = h * 0.07
        let trunk: [CGPoint] = [
            CGPoint(x: base.x - tw, y: base.y),
            CGPoint(x: base.x - tw * 0.6, y: base.y - h * 0.42),
            CGPoint(x: base.x + tw * 0.6, y: base.y - h * 0.42),
            CGPoint(x: base.x + tw, y: base.y)
        ]
        c.fillPoly(trunk, top: Palette.woodMid, bottom: Palette.woodDark)
        c.strokeLine(CGPoint(x: base.x - tw * 0.1, y: base.y - h * 0.05),
                     CGPoint(x: base.x - tw * 0.05, y: base.y - h * 0.35),
                     Palette.woodLight.opacity(0.5), width: h * 0.012)

        // canopy – three tonal passes give a painted, layered look
        let cx = base.x, cy = base.y - h * 0.64
        let lumps: [(CGFloat, CGFloat, CGFloat)] = [
            (0, 0, 0.26), (-0.17, 0.07, 0.19), (0.18, 0.06, 0.2),
            (-0.08, -0.15, 0.18), (0.1, -0.14, 0.17), (0, 0.14, 0.18)
        ]
        for l in lumps {
            c.fillEllipse(CGPoint(x: cx + l.0 * h + h * 0.02, y: cy + l.1 * h + h * 0.03),
                          rx: l.2 * h, ry: l.2 * h * 0.9, Color(hex: 0x4F7A3E))
        }
        for l in lumps {
            c.fillEllipse(CGPoint(x: cx + l.0 * h, y: cy + l.1 * h),
                          rx: l.2 * h * 0.92, ry: l.2 * h * 0.84, Color(hex: 0x75A04E))
        }
        for l in lumps {
            c.fillEllipse(CGPoint(x: cx + l.0 * h - h * 0.025, y: cy + l.1 * h - h * 0.035),
                          rx: l.2 * h * 0.6, ry: l.2 * h * 0.5, Color(hex: 0xA3C76F, opacity: 0.8))
        }
        for _ in 0..<26 {
            let a = rng.range(0, .pi * 2), r = rng.range(0.02, 0.3)
            let p = CGPoint(x: cx + cos(a) * r * h, y: cy + sin(a) * r * h * 0.85)
            let col: Color = blossom && rng.next() > 0.5 ? Palette.peach : rng.pick(leafGreens)
            c.fillEllipse(p, rx: h * 0.028, ry: h * 0.02, col.opacity(0.9))
        }
    }

    // MARK: Bush

    static func bush(_ c: inout GraphicsContext, base: CGPoint, width w: CGFloat, seed: UInt64,
                     flowers: Color? = nil) {
        var rng = SeededRandom(seed)
        c.fillEllipse(CGPoint(x: base.x, y: base.y + w * 0.02), rx: w * 0.55, ry: w * 0.12,
                      Color(hex: 0x3B2A1A, opacity: 0.15))
        let lumps: [(CGFloat, CGFloat, CGFloat)] = [(-0.28, -0.12, 0.26), (0.28, -0.1, 0.24), (0, -0.2, 0.3)]
        for l in lumps {
            c.fillEllipse(CGPoint(x: base.x + l.0 * w + w * 0.02, y: base.y + l.1 * w + w * 0.03),
                          rx: l.2 * w, ry: l.2 * w * 0.85, Color(hex: 0x557F42))
        }
        for l in lumps {
            c.fillEllipse(CGPoint(x: base.x + l.0 * w, y: base.y + l.1 * w),
                          rx: l.2 * w * 0.92, ry: l.2 * w * 0.78, Color(hex: 0x7CA855))
            c.fillEllipse(CGPoint(x: base.x + l.0 * w - w * 0.03, y: base.y + l.1 * w - w * 0.05),
                          rx: l.2 * w * 0.5, ry: l.2 * w * 0.4, Color(hex: 0xA8CB75, opacity: 0.8))
        }
        if let f = flowers {
            for _ in 0..<7 {
                let p = CGPoint(x: base.x + rng.cg(-0.4, 0.4) * w, y: base.y - rng.cg(0.05, 0.4) * w)
                c.fillEllipse(p, rx: w * 0.04, ry: w * 0.04, f)
                c.fillEllipse(p, rx: w * 0.014, ry: w * 0.014, Palette.sun)
            }
        }
    }

    // MARK: Stones

    static func stone(_ c: inout GraphicsContext, at p: CGPoint, size s: CGFloat) {
        c.fillEllipse(CGPoint(x: p.x + s * 0.08, y: p.y + s * 0.12), rx: s * 0.55, ry: s * 0.3,
                      Color(hex: 0x3B2A1A, opacity: 0.15))
        c.fillEllipse(p, rx: s * 0.5, ry: s * 0.32, Palette.stone.darker(0.12))
        c.fillEllipse(CGPoint(x: p.x - s * 0.06, y: p.y - s * 0.06), rx: s * 0.4, ry: s * 0.22, Palette.stone)
        c.fillEllipse(CGPoint(x: p.x - s * 0.14, y: p.y - s * 0.12), rx: s * 0.16, ry: s * 0.07,
                      Color.white.opacity(0.35))
    }

    // MARK: Grass tufts

    static func tuft(_ c: inout GraphicsContext, at p: CGPoint, size s: CGFloat, seed: UInt64) {
        var rng = SeededRandom(seed)
        for i in 0..<5 {
            let t = CGFloat(i) / 4 - 0.5
            let tip = CGPoint(x: p.x + t * s * 1.2 + rng.cg(-0.2, 0.2) * s, y: p.y - s * rng.cg(0.7, 1.2))
            var path = Path()
            path.move(to: CGPoint(x: p.x + t * s * 0.5, y: p.y))
            path.addQuadCurve(to: tip, control: CGPoint(x: p.x + t * s * 0.6, y: p.y - s * 0.6))
            c.stroke(path, with: .color(rng.pick([Palette.grassDark, Palette.olive.opacity(0.8), Palette.grassMid.darker(0.1)])),
                     style: StrokeStyle(lineWidth: s * 0.16, lineCap: .round))
        }
    }

    // MARK: Fence

    /// Picket fence between two points (posts are evenly spaced, rails follow the line).
    static func fence(_ c: inout GraphicsContext, from a: CGPoint, to b: CGPoint, posts: Int, height h: CGFloat) {
        guard posts > 1 else { return }
        let rails: [CGFloat] = [0.32, 0.72]
        for r in rails {
            c.strokeLine(CGPoint(x: a.x, y: a.y - h * r), CGPoint(x: b.x, y: b.y - h * r),
                         Palette.woodMid, width: h * 0.11)
        }
        for i in 0..<posts {
            let t = CGFloat(i) / CGFloat(posts - 1)
            let p = lerp(a, b, t)
            let w = h * 0.17
            c.fillEllipse(CGPoint(x: p.x + w * 0.4, y: p.y + 0.1), rx: w * 1.1, ry: w * 0.35,
                          Color(hex: 0x3B2A1A, opacity: 0.14))
            let post: [CGPoint] = [
                CGPoint(x: p.x - w / 2, y: p.y), CGPoint(x: p.x - w / 2, y: p.y - h),
                CGPoint(x: p.x, y: p.y - h - w * 0.55), CGPoint(x: p.x + w / 2, y: p.y - h),
                CGPoint(x: p.x + w / 2, y: p.y)
            ]
            c.fillPoly(post, top: Palette.woodLight, bottom: Palette.woodMid)
            c.strokeLine(CGPoint(x: p.x + w * 0.2, y: p.y), CGPoint(x: p.x + w * 0.2, y: p.y - h),
                         Palette.woodDark.opacity(0.25), width: w * 0.22)
        }
    }
}
