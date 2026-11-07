import SwiftUI

/// Sandy winding paths with pebble edging and stepping stones, connecting the cottage door,
/// the garden beds, the pond and the fertilizer station.
struct GardenPathView: View {
    var body: some View {
        SceneCanvas { c in GardenPathView.draw(&c) }
            .accessibilityHidden(true)
    }

    /// Offsets a polyline sideways to make a ribbon; width grows slightly toward the viewer (perspective).
    private static func ribbon(_ pts: [CGPoint], width: CGFloat, grow: CGFloat) -> Path {
        var left: [CGPoint] = [], right: [CGPoint] = []
        for i in pts.indices {
            let prev = pts[max(i - 1, 0)], next = pts[min(i + 1, pts.count - 1)]
            var dx = next.x - prev.x, dy = next.y - prev.y
            let len = max(0.001, (dx * dx + dy * dy).squareRoot())
            dx /= len; dy /= len
            let f = CGFloat(i) / CGFloat(max(pts.count - 1, 1))
            let w = (width + grow * f) / 2
            left.append(CGPoint(x: pts[i].x - dy * w, y: pts[i].y + dx * w))
            right.append(CGPoint(x: pts[i].x + dy * w, y: pts[i].y - dx * w))
        }
        var p = Path()
        p.move(to: left[0])
        for q in left.dropFirst() { p.addLine(to: q) }
        for q in right.reversed() { p.addLine(to: q) }
        p.closeSubpath()
        return p
    }

    /// Catmull-Rom style densification so the polyline reads as a smooth curve.
    private static func dense(_ pts: [CGPoint], per: Int = 8) -> [CGPoint] {
        guard pts.count > 2 else { return pts }
        var out: [CGPoint] = []
        for i in 0..<(pts.count - 1) {
            let p0 = pts[max(i - 1, 0)], p1 = pts[i], p2 = pts[i + 1], p3 = pts[min(i + 2, pts.count - 1)]
            for s in 0..<per {
                let t = CGFloat(s) / CGFloat(per), t2 = t * t, t3 = t2 * t
                let x = 0.5 * ((2 * p1.x) + (-p0.x + p2.x) * t + (2 * p0.x - 5 * p1.x + 4 * p2.x - p3.x) * t2 + (-p0.x + 3 * p1.x - 3 * p2.x + p3.x) * t3)
                let y = 0.5 * ((2 * p1.y) + (-p0.y + p2.y) * t + (2 * p0.y - 5 * p1.y + 4 * p2.y - p3.y) * t2 + (-p0.y + 3 * p1.y - 3 * p2.y + p3.y) * t3)
                out.append(CGPoint(x: x, y: y))
            }
        }
        out.append(pts[pts.count - 1])
        return out
    }

    static func draw(_ c: inout GraphicsContext) {
        let segments: [([CGPoint], CGFloat, CGFloat)] = [
            (dense(GardenLayout.mainPath), 5.0, 3.0),
            (dense(GardenLayout.stationPath), 4.0, 0.5),
            (dense(GardenLayout.pondPath), 3.6, 0.5)
        ]
        // soft edge shadow + grass-meeting rim
        for (pts, w, g) in segments {
            c.fill(ribbon(pts, width: w + 1.6, grow: g), with: .color(Palette.sandDark.opacity(0.55)))
        }
        for (pts, w, g) in segments {
            let path = ribbon(pts, width: w, grow: g)
            c.fill(path, with: .linearGradient(Gradient(colors: [Palette.sand.lighter(0.15), Palette.sand]),
                                               startPoint: CGPoint(x: 50, y: 50), endPoint: CGPoint(x: 50, y: 135)))
        }
        // pebbles & texture
        var rng = SeededRandom(77)
        for (pts, w, _) in segments {
            for _ in 0..<Int(Double(pts.count) * 1.2) {
                let p = pts[Int(rng.next() * Double(pts.count)) % pts.count]
                let q = CGPoint(x: p.x + rng.cg(-w * 0.4, w * 0.4), y: p.y + rng.cg(-0.8, 0.8))
                c.fillEllipse(q, rx: rng.cg(0.25, 0.6), ry: rng.cg(0.15, 0.35), rng.pick([Palette.sandDark, Palette.stone, Palette.sandDark.darker(0.1)]).opacity(0.7))
            }
        }
        // pebble edging
        for (pts, w, _) in segments {
            for (i, p) in pts.enumerated() where i % 3 == 0 {
                let side: CGFloat = i % 2 == 0 ? -1 : 1
                c.fillEllipse(CGPoint(x: p.x + side * (w / 2 + 0.7), y: p.y + 0.3), rx: 0.55, ry: 0.35,
                              Palette.stone.opacity(0.85))
            }
        }
        // stepping stones at the cottage door
        SceneArt.stone(&c, at: CGPoint(x: 39.5, y: 61.6), size: 3.2)
        SceneArt.stone(&c, at: CGPoint(x: 43.4, y: 64.4), size: 2.8)
    }
}
