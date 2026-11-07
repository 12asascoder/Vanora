import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

// MARK: - Colour helpers

extension Color {
    /// 0xRRGGBB initialiser.
    init(hex: UInt32, opacity: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: opacity)
    }

    fileprivate func components() -> (r: Double, g: Double, b: Double, a: Double) {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        UIColor(self).getRed(&r, green: &g, blue: &b, alpha: &a)
        return (Double(r), Double(g), Double(b), Double(a))
    }

    /// Linear mix toward another colour (0 = self, 1 = other).
    func mixed(with other: Color, amount: Double) -> Color {
        let a = components(), b = other.components()
        let t = min(max(amount, 0), 1)
        return Color(.sRGB,
                     red: a.r + (b.r - a.r) * t,
                     green: a.g + (b.g - a.g) * t,
                     blue: a.b + (b.b - a.b) * t,
                     opacity: a.a + (b.a - a.a) * t)
    }

    func darker(_ amount: Double = 0.2) -> Color { mixed(with: .black, amount: amount) }
    func lighter(_ amount: Double = 0.2) -> Color { mixed(with: .white, amount: amount) }
}

// MARK: - Palette (earthy greens, sage, cream, peach, terracotta)

enum Palette {
    // Sky & light
    static let skyTop       = Color(hex: 0xFBF1DE)
    static let skyBottom    = Color(hex: 0xF7D9BC)
    static let sun          = Color(hex: 0xFFE8A8)
    static let cloud        = Color(hex: 0xFFFaf0)

    // Ground
    static let grassLight   = Color(hex: 0xB5CF84)
    static let grassMid     = Color(hex: 0x98BA6C)
    static let grassDark    = Color(hex: 0x7BA15A)
    static let hillFar      = Color(hex: 0xC4D4A8)
    static let hillNear     = Color(hex: 0xAFC58E)

    // Earth & wood
    static let soil         = Color(hex: 0x6B4A33)
    static let soilDark     = Color(hex: 0x4B3324)
    static let sand         = Color(hex: 0xE8D3A8)
    static let sandDark     = Color(hex: 0xCDB487)
    static let stone        = Color(hex: 0xB9AD9C)
    static let woodLight    = Color(hex: 0xD9A86C)
    static let woodMid      = Color(hex: 0xB9814A)
    static let woodDark     = Color(hex: 0x7A5233)

    // Accents
    static let cream        = Color(hex: 0xFBF3E0)
    static let peach        = Color(hex: 0xF4B996)
    static let terracotta   = Color(hex: 0xC8694A)
    static let sage         = Color(hex: 0x9DB59A)
    static let olive        = Color(hex: 0x7C8A4A)
    static let ink          = Color(hex: 0x4A3B2A)
}

// MARK: - Deterministic random (so the artwork never "jumps" between redraws)

struct SeededRandom {
    private var state: UInt64
    init(_ seed: UInt64) {
        state = seed &* 6364136223846793005 &+ 1442695040888963407
    }
    mutating func next() -> Double {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return Double((state >> 33) & 0xFFFFFF) / Double(0x1000000)
    }
    mutating func range(_ a: Double, _ b: Double) -> Double { a + (b - a) * next() }
    mutating func cg(_ a: CGFloat, _ b: CGFloat) -> CGFloat { CGFloat(range(Double(a), Double(b))) }
    mutating func pick<T>(_ items: [T]) -> T { items[Int(next() * Double(items.count)) % items.count] }
}

// MARK: - Geometry helpers

func lerp(_ a: CGPoint, _ b: CGPoint, _ t: CGFloat) -> CGPoint {
    CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
}

extension Path {
    static func polygon(_ points: [CGPoint]) -> Path {
        var p = Path()
        guard let first = points.first else { return p }
        p.move(to: first)
        for q in points.dropFirst() { p.addLine(to: q) }
        p.closeSubpath()
        return p
    }

    /// Smooth curve passing near the given control points (mid-point quadratic smoothing).
    static func smooth(_ pts: [CGPoint]) -> Path {
        var p = Path()
        guard pts.count > 1 else { return p }
        p.move(to: pts[0])
        if pts.count == 2 { p.addLine(to: pts[1]); return p }
        p.addLine(to: lerp(pts[0], pts[1], 0.5))
        for i in 1..<(pts.count - 1) {
            p.addQuadCurve(to: lerp(pts[i], pts[i + 1], 0.5), control: pts[i])
        }
        p.addLine(to: pts[pts.count - 1])
        return p
    }
}

extension GraphicsContext {
    func fillPoly(_ pts: [CGPoint], _ color: Color) {
        fill(Path.polygon(pts), with: .color(color))
    }
    func fillPoly(_ pts: [CGPoint], top: Color, bottom: Color) {
        guard let minY = pts.map({ $0.y }).min(), let maxY = pts.map({ $0.y }).max() else { return }
        fill(Path.polygon(pts),
             with: .linearGradient(Gradient(colors: [top, bottom]),
                                   startPoint: CGPoint(x: 0, y: minY),
                                   endPoint: CGPoint(x: 0, y: maxY)))
    }
    func strokeLine(_ a: CGPoint, _ b: CGPoint, _ color: Color, width: CGFloat) {
        var p = Path()
        p.move(to: a)
        p.addLine(to: b)
        stroke(p, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round))
    }
    func fillEllipse(_ c: CGPoint, rx: CGFloat, ry: CGFloat, _ color: Color) {
        fill(Path(ellipseIn: CGRect(x: c.x - rx, y: c.y - ry, width: 2 * rx, height: 2 * ry)),
             with: .color(color))
    }
    func softShadow(_ path: Path, blur: CGFloat, opacity: Double) {
        drawLayer { layer in
            layer.addFilter(.blur(radius: blur))
            layer.fill(path, with: .color(Color(hex: 0x3B2A1A, opacity: opacity)))
        }
    }
}

// MARK: - Isometric box faces (2:1 projection)

struct IsoFaces {
    let top: [CGPoint]
    let left: [CGPoint]
    let right: [CGPoint]
    let center: CGPoint
    let width: CGFloat
    let boxHeight: CGFloat

    /// `center` is the centre of the top diamond.
    init(center c: CGPoint, width w: CGFloat, boxHeight bh: CGFloat) {
        let hh = w / 2
        let t = CGPoint(x: c.x, y: c.y - hh / 2)
        let r = CGPoint(x: c.x + w / 2, y: c.y)
        let b = CGPoint(x: c.x, y: c.y + hh / 2)
        let l = CGPoint(x: c.x - w / 2, y: c.y)
        top = [t, r, b, l]
        left = [l, b, CGPoint(x: b.x, y: b.y + bh), CGPoint(x: l.x, y: l.y + bh)]
        right = [b, r, CGPoint(x: r.x, y: r.y + bh), CGPoint(x: b.x, y: b.y + bh)]
        center = c
        width = w
        boxHeight = bh
    }

    /// Diamond scaled about the centre (used for inner soil, rims, etc.)
    func insetTop(_ k: CGFloat) -> [CGPoint] {
        top.map { CGPoint(x: center.x + ($0.x - center.x) * k, y: center.y + ($0.y - center.y) * k) }
    }
}
