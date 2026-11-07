import SwiftUI

// MARK: - Leaf outlines (all drawn in the rect they are given; base = bottom centre)

/// Pointed leaf. `bend` shifts the tip sideways (in leaf-widths) so leaves can arch or droop.
struct LeafShape: Shape {
    var bend: CGFloat = 0
    var animatableData: CGFloat {
        get { bend }
        set { bend = newValue }
    }

    nonisolated func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        let x0 = rect.minX, y0 = rect.minY
        let bm = bend * w * 0.35
        let base = CGPoint(x: x0 + w * 0.5, y: y0 + h)
        let tip = CGPoint(x: x0 + w * 0.5 + bend * w * 0.9, y: y0 + h * 0.02)
        var p = Path()
        p.move(to: base)
        p.addCurve(to: tip,
                   control1: CGPoint(x: x0 + w * 1.08 + bm, y: y0 + h * 0.80),
                   control2: CGPoint(x: x0 + w * 0.90 + bm * 2, y: y0 + h * 0.30))
        p.addCurve(to: base,
                   control1: CGPoint(x: x0 + w * 0.10 + bm * 2, y: y0 + h * 0.30),
                   control2: CGPoint(x: x0 - w * 0.08 + bm, y: y0 + h * 0.80))
        p.closeSubpath()
        return p
    }
}

/// Mid-rib of a `LeafShape`.
struct LeafVein: Shape {
    var bend: CGFloat = 0
    var animatableData: CGFloat {
        get { bend }
        set { bend = newValue }
    }

    nonisolated func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + w * 0.5, y: rect.maxY))
        p.addQuadCurve(to: CGPoint(x: rect.minX + w * 0.5 + bend * w * 0.75, y: rect.minY + h * 0.14),
                       control: CGPoint(x: rect.minX + w * 0.5 + bend * w * 0.25, y: rect.minY + h * 0.55))
        return p
    }
}

/// Heart-shaped leaf (money plant): notch at the bottom, tip at the top.
struct HeartLeafShape: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + w * x, y: rect.minY + h * y)
        }
        var p = Path()
        p.move(to: pt(0.5, 0.86))
        p.addCurve(to: pt(0.04, 0.56), control1: pt(0.36, 1.04), control2: pt(0.0, 0.92))
        p.addCurve(to: pt(0.5, 0.0), control1: pt(0.08, 0.28), control2: pt(0.34, 0.10))
        p.addCurve(to: pt(0.96, 0.56), control1: pt(0.66, 0.10), control2: pt(0.92, 0.28))
        p.addCurve(to: pt(0.5, 0.86), control1: pt(1.0, 0.92), control2: pt(0.64, 1.04))
        p.closeSubpath()
        return p
    }
}

// MARK: - Fern frond

private nonisolated func frondCurve(in rect: CGRect, bend: CGFloat) -> (p0: CGPoint, c: CGPoint, p1: CGPoint) {
    let w = rect.width, h = rect.height
    return (CGPoint(x: rect.midX, y: rect.maxY),
            CGPoint(x: rect.midX + bend * w * 0.2, y: rect.minY + h * 0.45),
            CGPoint(x: rect.midX + bend * w * 1.1, y: rect.minY + h * 0.02))
}

/// Arching fern frond made of paired leaflets.
struct FernFrondShape: Shape {
    var bend: CGFloat = 0
    var animatableData: CGFloat {
        get { bend }
        set { bend = newValue }
    }

    nonisolated func path(in rect: CGRect) -> Path {
        let (p0, c, p1) = frondCurve(in: rect, bend: bend)
        var path = Path()
        let count = 11
        for i in 0..<count {
            let t = 0.16 + 0.80 * CGFloat(i) / CGFloat(count - 1)
            let mt = 1 - t
            let pos = CGPoint(x: mt * mt * p0.x + 2 * mt * t * c.x + t * t * p1.x,
                              y: mt * mt * p0.y + 2 * mt * t * c.y + t * t * p1.y)
            let dx = 2 * mt * (c.x - p0.x) + 2 * t * (p1.x - c.x)
            let dy = 2 * mt * (c.y - p0.y) + 2 * t * (p1.y - c.y)
            let len = max(0.001, (dx * dx + dy * dy).squareRoot())
            let d = CGPoint(x: dx / len, y: dy / len)
            let theta = atan2(d.y, d.x)
            let leafLen = rect.width * 0.5 * (1.0 - 0.72 * t)
            let half = rect.height * 0.028
            for side in [CGFloat(-1), CGFloat(1)] {
                let a = theta + side * 1.05
                let tip = CGPoint(x: pos.x + cos(a) * leafLen, y: pos.y + sin(a) * leafLen)
                let s1 = CGPoint(x: pos.x - d.x * half, y: pos.y - d.y * half)
                let s2 = CGPoint(x: pos.x + d.x * half, y: pos.y + d.y * half)
                path.move(to: s1)
                path.addQuadCurve(to: tip, control: CGPoint(x: (s1.x + tip.x) / 2 + d.x * half * 0.6,
                                                            y: (s1.y + tip.y) / 2 + d.y * half * 0.6))
                path.addLine(to: s2)
                path.closeSubpath()
            }
        }
        // terminal leaflet
        let tipEnd = CGPoint(x: p1.x, y: p1.y - rect.height * 0.02)
        path.move(to: CGPoint(x: p1.x - rect.width * 0.04, y: p1.y + rect.height * 0.07))
        path.addLine(to: tipEnd)
        path.addLine(to: CGPoint(x: p1.x + rect.width * 0.04, y: p1.y + rect.height * 0.07))
        path.closeSubpath()
        return path
    }
}

struct FrondStem: Shape {
    var bend: CGFloat = 0
    var animatableData: CGFloat {
        get { bend }
        set { bend = newValue }
    }

    nonisolated func path(in rect: CGRect) -> Path {
        let (p0, c, p1) = frondCurve(in: rect, bend: bend)
        var p = Path()
        p.move(to: p0)
        p.addQuadCurve(to: p1, control: c)
        return p
    }
}

// MARK: - Misc shapes

/// Decorative wavy skyline used for distant hills.
struct HillShape: Shape {
    var amplitude: CGFloat = 0.25
    var cycles: CGFloat = 1.5
    var phase: CGFloat = 0

    nonisolated func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        let steps = 40
        for i in 0...steps {
            let t = CGFloat(i) / CGFloat(steps)
            let y = rect.midY - sin((t * cycles + phase) * .pi * 2) * rect.height * amplitude
            p.addLine(to: CGPoint(x: rect.minX + rect.width * t, y: y))
        }
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

/// Soft cluster-of-circles cloud.
struct CloudShape: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        var p = Path()
        func e(_ cx: CGFloat, _ cy: CGFloat, _ rx: CGFloat, _ ry: CGFloat) {
            p.addEllipse(in: CGRect(x: rect.minX + w * (cx - rx), y: rect.minY + h * (cy - ry),
                                    width: w * rx * 2, height: h * ry * 2))
        }
        e(0.50, 0.62, 0.50, 0.30)
        e(0.30, 0.50, 0.20, 0.30)
        e(0.52, 0.38, 0.22, 0.34)
        e(0.72, 0.52, 0.18, 0.26)
        return p
    }
}

/// Curved banana peel crescent.
struct BananaPeelShape: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + w * 0.02, y: rect.minY + h * 0.30))
        p.addQuadCurve(to: CGPoint(x: rect.minX + w * 0.98, y: rect.minY + h * 0.22),
                       control: CGPoint(x: rect.minX + w * 0.50, y: rect.minY + h * 1.25))
        p.addQuadCurve(to: CGPoint(x: rect.minX + w * 0.02, y: rect.minY + h * 0.30),
                       control: CGPoint(x: rect.minX + w * 0.50, y: rect.minY + h * 0.62))
        p.closeSubpath()
        return p
    }
}

struct TrapezoidShape: Shape {
    /// Bottom width relative to the top width.
    var taper: CGFloat = 0.78
    nonisolated func path(in rect: CGRect) -> Path {
        let inset = rect.width * (1 - taper) / 2
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX - inset, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX + inset, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}
