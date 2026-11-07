import SwiftUI

// MARK: - Leaf description

enum LeafForm { case blade, heartOnStalk, frond, spike, bloom, spathe, fruit }
enum LeafPattern { case none, bands, spots }
enum LeafRole { case foliage, accent }

/// One animated element of a plant (a leaf, a frond, a flower, a fruit …).
/// Sizes are fractions of the plant's leaf-area height; angles are degrees from vertical.
struct LeafSpec: Identifiable {
    let id: Int
    var form: LeafForm
    var length: CGFloat
    var width: CGFloat
    var angle: Double
    var bend: CGFloat
    var color: Color
    var shade: Color
    var pattern: LeafPattern
    var trim: Color?
    var swayAmp: Double
    var swayDuration: Double
    var swayDelay: Double
    var growthDelay: Double
    var isNew: Bool
}

// MARK: - Per-species look

struct ColorPair {
    let base: Color
    let dark: Color
    init(_ base: UInt32, _ dark: UInt32) {
        self.base = Color(hex: base)
        self.dark = Color(hex: dark)
    }
}

struct PlantLook {
    let foliage: ColorPair
    let accent: ColorPair
    let pattern: LeafPattern
    let trim: Color?
    /// Angle (degrees from vertical) leaves relax toward when the plant is wilted.
    let droopLimit: Double
}

extension PlantKind {
    var look: PlantLook {
        switch self {
        case .moneyPlant:
            return PlantLook(foliage: ColorPair(0x74B552, 0x3F7D3A), accent: ColorPair(0x74B552, 0x3F7D3A),
                             pattern: .none, trim: nil, droopLimit: 108)
        case .peaceLily:
            return PlantLook(foliage: ColorPair(0x438F58, 0x23603A), accent: ColorPair(0xFBF6E6, 0xF0CF55),
                             pattern: .none, trim: nil, droopLimit: 102)
        case .tulsi:
            return PlantLook(foliage: ColorPair(0x7DB654, 0x4A8A3A), accent: ColorPair(0xA97FC4, 0x6D4A8A),
                             pattern: .none, trim: nil, droopLimit: 92)
        case .snakePlant:
            return PlantLook(foliage: ColorPair(0x6A9A55, 0x34633A), accent: ColorPair(0x6A9A55, 0x34633A),
                             pattern: .bands, trim: Color(hex: 0xD9CC72), droopLimit: 42)
        case .aloeVera:
            return PlantLook(foliage: ColorPair(0x93C08B, 0x5E9168), accent: ColorPair(0x93C08B, 0x5E9168),
                             pattern: .spots, trim: nil, droopLimit: 82)
        case .fern:
            return PlantLook(foliage: ColorPair(0x6FB663, 0x3F8A43), accent: ColorPair(0x6FB663, 0x3F8A43),
                             pattern: .none, trim: nil, droopLimit: 104)
        case .tomato:
            return PlantLook(foliage: ColorPair(0x6FA845, 0x41782F), accent: ColorPair(0xE0573F, 0xA43224),
                             pattern: .none, trim: nil, droopLimit: 88)
        }
    }
}

// MARK: - Blueprint

/// Turns (species, status) into a list of leaf specs. Because the ids are stable, SwiftUI animates
/// angle, bend and colour smoothly when the status changes (drooping ⇄ upright, yellow ⇄ green).
enum PlantBlueprint {
    private struct Seed {
        var angle: Double
        var len: CGFloat
        var wid: CGFloat
        var form: LeafForm = .blade
        var role: LeafRole = .foliage
        var bend: CGFloat = 0
        var delay: Double = 0
        var isNew = false

        init(_ angle: Double, _ len: CGFloat, _ wid: CGFloat,
             form: LeafForm = .blade, role: LeafRole = .foliage,
             bend: CGFloat = 0, delay: Double = 0, isNew: Bool = false) {
            self.angle = angle; self.len = len; self.wid = wid
            self.form = form; self.role = role
            self.bend = bend; self.delay = delay; self.isNew = isNew
        }
    }

    private static func seeds(for kind: PlantKind) -> [Seed] {
        switch kind {
        case .snakePlant:
            return [Seed(-27, 0.60, 0.13, delay: 0.35), Seed(-14, 0.84, 0.15, delay: 0.10),
                    Seed(-4, 1.00, 0.16), Seed(7, 0.92, 0.15, delay: 0.05),
                    Seed(17, 0.72, 0.14, delay: 0.25), Seed(28, 0.50, 0.12, delay: 0.40),
                    Seed(1, 0.46, 0.11, isNew: true), Seed(-19, 0.40, 0.10, isNew: true)]
        case .aloeVera:
            return [Seed(-60, 0.52, 0.20, delay: 0.30), Seed(-36, 0.70, 0.22, delay: 0.10),
                    Seed(-12, 0.80, 0.23), Seed(12, 0.78, 0.23, delay: 0.05),
                    Seed(37, 0.68, 0.22, delay: 0.15), Seed(61, 0.52, 0.20, delay: 0.35),
                    Seed(-46, 0.40, 0.19, delay: 0.40), Seed(-18, 0.46, 0.20, delay: 0.30),
                    Seed(21, 0.46, 0.20, delay: 0.30), Seed(49, 0.38, 0.18, delay: 0.45),
                    Seed(0, 0.36, 0.15, isNew: true)]
        case .peaceLily:
            return [Seed(-62, 0.50, 0.21, delay: 0.30), Seed(-42, 0.66, 0.24, delay: 0.15),
                    Seed(-22, 0.78, 0.25, delay: 0.05), Seed(-4, 0.86, 0.26),
                    Seed(16, 0.80, 0.25, delay: 0.05), Seed(36, 0.68, 0.24, delay: 0.15),
                    Seed(58, 0.50, 0.21, delay: 0.30),
                    Seed(-9, 0.98, 0.17, form: .spathe, role: .accent, delay: 0.55),
                    Seed(12, 0.82, 0.15, form: .spathe, role: .accent, delay: 0.65),
                    Seed(28, 0.42, 0.17, isNew: true), Seed(-30, 0.38, 0.16, isNew: true)]
        case .fern:
            return [Seed(-68, 0.58, 0.34, bend: -0.45, delay: 0.30), Seed(-47, 0.72, 0.36, bend: -0.40, delay: 0.15),
                    Seed(-27, 0.82, 0.36, bend: -0.30, delay: 0.05), Seed(-8, 0.88, 0.36, bend: -0.15),
                    Seed(10, 0.85, 0.36, bend: 0.15, delay: 0.02), Seed(29, 0.80, 0.36, bend: 0.30, delay: 0.08),
                    Seed(49, 0.72, 0.36, bend: 0.40, delay: 0.18), Seed(69, 0.58, 0.34, bend: 0.45, delay: 0.32),
                    Seed(2, 0.48, 0.28, bend: 0.1, isNew: true), Seed(-19, 0.40, 0.26, bend: -0.1, isNew: true)]
        case .moneyPlant:
            return [Seed(-78, 0.50, 0.30, form: .heartOnStalk, delay: 0.35),
                    Seed(-55, 0.62, 0.32, form: .heartOnStalk, delay: 0.20),
                    Seed(-33, 0.74, 0.34, form: .heartOnStalk, delay: 0.08),
                    Seed(-12, 0.86, 0.34, form: .heartOnStalk),
                    Seed(10, 0.80, 0.34, form: .heartOnStalk, delay: 0.04),
                    Seed(32, 0.70, 0.33, form: .heartOnStalk, delay: 0.12),
                    Seed(55, 0.58, 0.31, form: .heartOnStalk, delay: 0.25),
                    Seed(76, 0.46, 0.29, form: .heartOnStalk, delay: 0.40),
                    Seed(0, 0.52, 0.26, form: .heartOnStalk, isNew: true),
                    Seed(-22, 0.40, 0.23, form: .heartOnStalk, isNew: true)]
        case .tulsi:
            return [Seed(-62, 0.30, 0.20, delay: 0.35), Seed(-44, 0.40, 0.22, delay: 0.20),
                    Seed(-26, 0.50, 0.24, delay: 0.08), Seed(-9, 0.56, 0.25),
                    Seed(8, 0.54, 0.25, delay: 0.04), Seed(25, 0.48, 0.24, delay: 0.10),
                    Seed(43, 0.40, 0.22, delay: 0.22), Seed(62, 0.30, 0.20, delay: 0.36),
                    Seed(-17, 0.36, 0.20, delay: 0.30), Seed(18, 0.34, 0.20, delay: 0.32),
                    Seed(-12, 0.88, 0.07, form: .spike, role: .accent, delay: 0.55),
                    Seed(5, 0.98, 0.07, form: .spike, role: .accent, delay: 0.62),
                    Seed(20, 0.80, 0.06, form: .spike, role: .accent, delay: 0.70),
                    Seed(-2, 0.42, 0.20, isNew: true), Seed(30, 0.30, 0.17, isNew: true)]
        case .tomato:
            return [Seed(0, 0.96, 0.035, delay: 0.0),
                    Seed(-72, 0.38, 0.20, delay: 0.30), Seed(-50, 0.48, 0.22, delay: 0.15),
                    Seed(-28, 0.58, 0.23, delay: 0.06), Seed(28, 0.58, 0.23, delay: 0.06),
                    Seed(50, 0.48, 0.22, delay: 0.15), Seed(72, 0.38, 0.20, delay: 0.30),
                    Seed(-9, 0.64, 0.22, delay: 0.02), Seed(10, 0.55, 0.21, delay: 0.04),
                    Seed(-36, 0.40, 0.14, form: .fruit, role: .accent, delay: 0.55),
                    Seed(31, 0.32, 0.13, form: .fruit, role: .accent, delay: 0.62),
                    Seed(54, 0.22, 0.12, form: .fruit, role: .accent, delay: 0.70),
                    Seed(4, 0.46, 0.18, isNew: true)]
        }
    }

    private static func droopAmount(_ status: PlantStatus) -> Double {
        switch status {
        case .healthy:    return 0
        case .affected:   return 1
        case .recovering: return 0.28
        }
    }

    static func leaves(for kind: PlantKind, status: PlantStatus, phase: Double) -> [LeafSpec] {
        let look = kind.look
        let amountBase = droopAmount(status)
        var out: [LeafSpec] = []

        for (i, s) in seeds(for: kind).enumerated() {
            let variation = 0.7 + 0.3 * Double((i * 7) % 5) / 4.0
            let amount = s.isNew ? 0 : amountBase * variation
            let sign: Double = s.angle >= 0 ? 1 : -1
            let mag = abs(s.angle)
            let limit = look.droopLimit + (s.role == .accent ? 14 : 0)
            let target = max(limit, mag)
            let angle = sign * (mag + (target - mag) * amount)
            let length = s.len * (1 - 0.16 * CGFloat(amount)) * (status == .affected ? status.leafLengthFactor : 1)
            let bend = s.bend + CGFloat(sign) * CGFloat(0.5 * amount)

            let pair = s.role == .accent ? look.accent : look.foliage
            var color = pair.base
            var shade = pair.dark
            switch status {
            case .healthy:
                if s.isNew { color = color.mixed(with: Color(hex: 0xB4DD6E), amount: 0.45) }
            case .affected:
                let tint = (i % 3 == 2) ? Color(hex: 0x9A7B3F) : Color(hex: 0xD2BE4A)
                let k = s.role == .accent ? 0.5 : 0.72
                color = color.mixed(with: tint, amount: k)
                shade = shade.mixed(with: tint, amount: k * 0.8)
            case .recovering:
                if s.isNew {
                    color = color.mixed(with: Color(hex: 0xB4DD6E), amount: 0.7)
                } else if i % 2 == 0 {
                    color = color.mixed(with: Color(hex: 0xD2BE4A), amount: 0.3)
                }
            }

            let wobble = 0.7 + 0.3 * abs(sin(Double(i) + phase))
            out.append(LeafSpec(
                id: i,
                form: s.form,
                length: length,
                width: s.wid,
                angle: angle,
                bend: bend,
                color: color,
                shade: shade,
                pattern: s.form == .blade ? look.pattern : .none,
                trim: s.form == .blade ? look.trim : nil,
                swayAmp: kind.swayAmplitude * status.swayFactor * wobble,
                swayDuration: kind.swayDuration * (0.85 + 0.3 * Double((i * 3) % 5) / 4.0),
                swayDelay: phase + Double(i) * 0.31,
                growthDelay: s.delay,
                isNew: s.isNew))
        }
        return out
    }
}
