import SwiftUI

// MARK: - Shared drawing helpers

enum GardenShapes {
    /// A circle path centred on `center`.
    static func disc(_ center: CGPoint, diameter: CGFloat) -> Path {
        Path(ellipseIn: CGRect(
            x: center.x - diameter / 2,
            y: center.y - diameter / 2,
            width: diameter,
            height: diameter
        ))
    }
}

/// A small floating particle: start centre and size, both in scene units.
struct GardenParticleSpec: Sendable {
    let center: CGPoint
    let size: CGFloat
}

// MARK: - Compost corner and chimney

/// Chimney smoke, compost steam, bubbling fertiliser bucket and the stirring stick.
/// Drawn in one Canvas in scene units, so it stays smooth and cheap.
/// Positions are those of the original artwork; `stations` moves the compost effects with the compost corner.
struct GardenStationLife: View {
    let viewport: GardenViewport
    let time: Double
    var stations: GardenStations = .classic

    private static let steam = [
        GardenParticleSpec(center: CGPoint(x: 82.7, y: 127.2), size: 2.4),
        GardenParticleSpec(center: CGPoint(x: 84.4, y: 127.7), size: 2.4),
        GardenParticleSpec(center: CGPoint(x: 86.0, y: 127.2), size: 2.4),
        GardenParticleSpec(center: CGPoint(x: 87.6, y: 127.8), size: 2.4),
        GardenParticleSpec(center: CGPoint(x: 89.2, y: 127.4), size: 2.4)
    ]

    private static let bubbles = [
        GardenParticleSpec(center: CGPoint(x: 71.15, y: 138.45), size: 0.7),
        GardenParticleSpec(center: CGPoint(x: 72.6, y: 138.6), size: 0.6),
        GardenParticleSpec(center: CGPoint(x: 74.15, y: 138.35), size: 0.7),
        GardenParticleSpec(center: CGPoint(x: 75.35, y: 138.65), size: 0.5)
    ]

    var body: some View {
        Canvas { context, _ in
            context.scaleBy(x: viewport.unit, y: viewport.unit)
            drawChimneySmoke(in: context)
            var compost = context
            stations.compost.apply(to: &compost)
            drawCompostSteam(in: compost)
            drawBucketBubbles(in: compost)
            drawStirringStick(in: compost)
        }
        .frame(width: viewport.worldSize.width, height: viewport.worldSize.height)
        .allowsHitTesting(false)
    }

    private func drawChimneySmoke(in context: GraphicsContext) {
        for puff in 0..<4 {
            let progress = GardenMotion.cycle(time, period: 6, offset: Double(puff) * 1.5)
            let fadeIn = progress < 0.12
            var layer = context
            layer.opacity = fadeIn ? 0.55 * progress / 0.12 : 0.55 * (1 - (progress - 0.12) / 0.88)
            let center = CGPoint(x: 22.7 + 4.8 * progress, y: 20.5 - 15.6 * progress)
            let diameter = 3 * (0.45 + 1.05 * progress)
            layer.fill(GardenShapes.disc(center, diameter: diameter), with: .color(.white))
        }
    }

    private func drawCompostSteam(in context: GraphicsContext) {
        for (index, wisp) in Self.steam.enumerated() {
            let progress = GardenMotion.cycle(time, period: 5, offset: Double(index))
            let eased = GardenMotion.easeOut(progress)
            var layer = context
            layer.opacity = progress < 0.2 ? 0.35 * progress / 0.2 : 0.35 * (1 - (progress - 0.2) / 0.8)
            let center = CGPoint(x: wisp.center.x + 0.72 * eased, y: wisp.center.y - 11.5 * eased)
            let diameter = wisp.size * (0.5 + 0.9 * eased)
            layer.fill(GardenShapes.disc(center, diameter: diameter), with: .color(.white))
        }
    }

    private func drawBucketBubbles(in context: GraphicsContext) {
        for (index, bubble) in Self.bubbles.enumerated() {
            let progress = GardenMotion.cycle(time, period: 2.6, offset: Double(index) * 0.7)
            let eased = GardenMotion.easeOut(progress)
            var layer = context
            layer.opacity = 0.9 * (1 - eased)
            let center = CGPoint(x: bubble.center.x, y: bubble.center.y - 1.4 * bubble.size * eased)
            let diameter = bubble.size * (0.6 + 0.6 * eased)
            layer.fill(GardenShapes.disc(center, diameter: diameter), with: .color(GardenPalette.bubble))
        }
    }

    private func drawStirringStick(in context: GraphicsContext) {
        var stick = context
        stick.translateBy(x: 78.175, y: 129.9)
        stick.rotate(by: .degrees(27 + 9 * GardenMotion.swing(time, period: 3.5)))
        let blade = Path(roundedRect: CGRect(x: -0.375, y: 0, width: 0.75, height: 10), cornerRadius: 0.2)
        let grain = Gradient(colors: [GardenPalette.wood, GardenPalette.woodLight])
        stick.fill(
            blade,
            with: .linearGradient(grain, startPoint: CGPoint(x: -0.375, y: 0), endPoint: CGPoint(x: 0.375, y: 0))
        )
    }
}

// MARK: - Plant clinic

/// Healing rings and sparkles around the patient, and light glinting across the clinic's medical sign.
/// Positions are those of the original artwork; `stations` moves them with the clinic stall.
struct GardenClinicLife: View {
    let viewport: GardenViewport
    let time: Double
    let hasPatient: Bool
    var stations: GardenStations = .classic

    private static let sparkles = [
        GardenParticleSpec(center: CGPoint(x: 20.1, y: 128.1), size: 2.2),
        GardenParticleSpec(center: CGPoint(x: 25.1, y: 127.1), size: 2.2)
    ]

    /// The hanging "+" sign under the awning, in scene units.
    private static let sign = CGRect(x: 17.6, y: 126.3, width: 8.8, height: 3.4)
    private static let crossTile = CGRect(x: 19.6, y: 126.95, width: 2.2, height: 2.1)

    var body: some View {
        Canvas { context, _ in
            context.scaleBy(x: viewport.unit, y: viewport.unit)
            var clinic = context
            stations.clinic.apply(to: &clinic)
            if hasPatient {
                drawHealingRings(in: clinic)
                drawSparkles(in: clinic)
            }
            drawSignGlint(in: clinic)
        }
        .frame(width: viewport.worldSize.width, height: viewport.worldSize.height)
        .allowsHitTesting(false)
    }

    private func drawHealingRings(in context: GraphicsContext) {
        let center = CGPoint(x: 21.1, y: 128.1)
        for ring in 0..<2 {
            let progress = GardenMotion.cycle(time, period: 2.4, offset: Double(ring) * 1.2)
            let eased = GardenMotion.easeOut(progress)
            var layer = context
            layer.opacity = 0.9 * (1 - eased)
            let diameter = 9 * (0.4 + 1.2 * eased)
            layer.stroke(
                GardenShapes.disc(center, diameter: diameter),
                with: .color(GardenPalette.forest.opacity(0.45)),
                lineWidth: 2 / (viewport.unit * stations.clinic.scale)
            )
        }
    }

    private func drawSparkles(in context: GraphicsContext) {
        for (index, sparkle) in Self.sparkles.enumerated() {
            let shine = GardenMotion.pulse(GardenMotion.cycle(time, period: 1.8, offset: -0.37 * Double(index)))
            var layer = context
            layer.opacity = shine
            let diameter = sparkle.size * (0.4 + 0.8 * shine)
            let glow = Gradient(stops: [
                Gradient.Stop(color: .white, location: 0),
                Gradient.Stop(color: GardenPalette.sunlight.opacity(0.9), location: 0.35),
                Gradient.Stop(color: GardenPalette.sunlight.opacity(0), location: 0.7)
            ])
            layer.fill(
                GardenShapes.disc(sparkle.center, diameter: diameter),
                with: .radialGradient(glow, center: sparkle.center, startRadius: 0, endRadius: diameter * 0.707)
            )
        }
    }

    /// A band of light sweeps across the sign every few seconds and the green cross glows softly.
    private func drawSignGlint(in context: GraphicsContext) {
        let sign = Self.sign
        var glint = context
        glint.clip(to: Path(roundedRect: sign, cornerRadius: 0.8))
        let progress = GardenMotion.cycle(time, period: 3.6)
        if progress < 0.4 {
            let travel = progress / 0.4
            let left = sign.minX - 3 + (sign.width + 6) * travel
            var band = Path()
            band.move(to: CGPoint(x: left, y: sign.minY))
            band.addLine(to: CGPoint(x: left + 1.6, y: sign.minY))
            band.addLine(to: CGPoint(x: left + 0.6, y: sign.maxY))
            band.addLine(to: CGPoint(x: left - 1, y: sign.maxY))
            band.closeSubpath()
            glint.opacity = 0.6 * sin(travel * .pi)
            glint.fill(band, with: .color(.white))
        }
        var halo = context
        halo.opacity = 0.25 + 0.45 * GardenMotion.breathe(time, period: 1.8)
        halo.stroke(
            Path(roundedRect: Self.crossTile.insetBy(dx: -0.25, dy: -0.25), cornerRadius: 0.45),
            with: .color(GardenPalette.sunlight),
            lineWidth: 0.35
        )
    }
}

// MARK: - Previews
#Preview("Garden effects") {
    GeometryReader { proxy in
        let viewport = GardenViewport(size: proxy.size)
        ZStack {
            GardenPalette.canvas
            GardenStationLife(viewport: viewport, time: 2)
            GardenClinicLife(viewport: viewport, time: 2, hasPatient: true)
        }
    }
    .frame(width: 390, height: 780)
}
