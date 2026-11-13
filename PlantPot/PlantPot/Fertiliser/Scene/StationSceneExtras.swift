import SwiftUI

// MARK: - Station overlays

/// What happens at the compost corner while a step is in progress, drawn in scene space.
struct StationStepExtras: View {
    let viewport: GardenViewport
    let time: Double
    let effect: PrepEffect
    let spot: StationSpot

    var body: some View {
        let point = spot.point
        ZStack(alignment: .topLeading) {
            switch effect {
            case .toss:
                stationGardener(asset: "garden-gardener-basket", left: point.xUnits - 14, top: point.yUnits - 8.5)
                TossedScraps(
                    viewport: viewport,
                    time: time,
                    origin: ScenePoint(xUnits: point.xUnits - 6.4, yUnits: point.yUnits - 3),
                    includesCarrot: true
                )
            case .stir:
                stationGardener(asset: "garden-gardener", left: point.xUnits - 12, top: point.yUnits - 9)
            case .feed:
                stationGardener(asset: "garden-gardener", left: point.xUnits - 14, top: point.yUnits - 9)
            case .wait, .strain:
                EmptyView()
            }
            StationEffectCanvas(viewport: viewport, time: time, effect: effect, point: point)
        }
    }

    private func stationGardener(asset: String, left: Double, top: Double) -> some View {
        GardenGardenerView(
            viewport: viewport,
            time: time,
            asset: asset,
            origin: ScenePoint(xUnits: left, yUnits: top)
        )
    }
}

// MARK: - Tossed scraps

/// Kitchen scraps arcing from the gardener's basket into the mix.
struct TossedScraps: View {
    let viewport: GardenViewport
    let time: Double
    /// Where the banana peel starts, top-left corner in scene units.
    let origin: ScenePoint
    var includesCarrot = false

    var body: some View {
        let scraps = includesCarrot ? TossedScrap.withCarrot : TossedScrap.basic
        ZStack(alignment: .topLeading) {
            ForEach(scraps) { scrap in
                scrapView(scrap)
            }
        }
        .allowsHitTesting(false)
    }

    private func scrapView(_ scrap: TossedScrap) -> some View {
        let frame = TossPath.frame(at: GardenMotion.cycle(time, period: 2.4, offset: scrap.delay))
        let width = viewport.length(scrap.width)
        let height = width / 2
        let left = viewport.length(origin.xUnits + scrap.shiftX)
        let top = viewport.length(origin.yUnits + scrap.shiftY)
        return Image(scrap.asset)
            .resizable()
            .frame(width: width, height: height)
            .rotationEffect(.degrees(frame.degrees))
            .offset(x: frame.offsetX * width, y: frame.offsetY * height)
            .opacity(frame.opacity)
            .position(x: left + width / 2, y: top + height / 2)
    }
}

/// One scrap in the toss: its art, size and where it starts relative to the peel.
struct TossedScrap: Identifiable, Sendable {
    let asset: String
    let width: Double
    let shiftX: Double
    let shiftY: Double
    let delay: Double

    var id: String { asset }

    static let basic = [
        TossedScrap(asset: "scrap-peel", width: 2.2, shiftX: 0, shiftY: 0, delay: 0),
        TossedScrap(asset: "scrap-shell", width: 1.7, shiftX: -0.4, shiftY: 0.4, delay: 0.8),
        TossedScrap(asset: "scrap-leaf", width: 2, shiftX: -0.2, shiftY: 0.2, delay: 1.6)
    ]

    static let withCarrot = [
        TossedScrap(asset: "scrap-peel", width: 2.2, shiftX: 0, shiftY: 0, delay: 0),
        TossedScrap(asset: "scrap-shell", width: 1.7, shiftX: -0.4, shiftY: 0.4, delay: 0.6),
        TossedScrap(asset: "scrap-carrot", width: 2.2, shiftX: 0.2, shiftY: -0.2, delay: 1.2),
        TossedScrap(asset: "scrap-leaf", width: 2, shiftX: -0.2, shiftY: 0.2, delay: 1.8)
    ]
}

/// Position, spin and fade of a scrap at a point in its arc. Offsets are in multiples of its own size.
struct TossFrame {
    var offsetX: Double
    var offsetY: Double
    var degrees: Double
    var opacity: Double
}

enum TossPath {
    static func frame(at progress: Double) -> TossFrame {
        let opacity: Double
        if progress < 0.1 {
            opacity = progress / 0.1
        } else if progress < 0.85 {
            opacity = 1
        } else {
            opacity = 1 - (progress - 0.85) / 0.15
        }
        if progress < 0.45 {
            let step = easeIn(progress / 0.45)
            return TossFrame(offsetX: 1.8 * step, offsetY: -2.6 * step, degrees: 150 * step, opacity: opacity)
        }
        if progress < 0.85 {
            let step = easeIn((progress - 0.45) / 0.4)
            return TossFrame(
                offsetX: 1.8 + 1.7 * step,
                offsetY: -2.6 + 5.4 * step,
                degrees: 150 + 150 * step,
                opacity: opacity
            )
        }
        let step = easeIn((progress - 0.85) / 0.15)
        return TossFrame(offsetX: 3.5, offsetY: 2.8 + 0.8 * step, degrees: 300 + 20 * step, opacity: opacity)
    }

    private static func easeIn(_ value: Double) -> Double {
        value * value
    }
}

// MARK: - Effect canvas

/// Bubbles while stirring, steam while resting, drips while straining and sparkles while feeding.
struct StationEffectCanvas: View {
    let viewport: GardenViewport
    let time: Double
    let effect: PrepEffect
    let point: ScenePoint

    var body: some View {
        Canvas { context, _ in
            context.scaleBy(x: viewport.unit, y: viewport.unit)
            let center = CGPoint(x: point.xUnits, y: point.yUnits)
            switch effect {
            case .stir:
                drawBubbles(in: context, around: center)
            case .wait:
                drawSteam(in: context, around: center)
            case .strain:
                drawDrips(in: context, around: center)
            case .feed:
                drawSparkles(in: context, around: center)
            case .toss:
                return
            }
        }
        .frame(width: viewport.worldSize.width, height: viewport.worldSize.height)
        .allowsHitTesting(false)
    }

    private func drawBubbles(in context: GraphicsContext, around center: CGPoint) {
        for bubble in 0..<4 {
            let progress = GardenMotion.cycle(time, period: 2.6, offset: Double(bubble) * 0.5)
            let eased = GardenMotion.easeOut(progress)
            var layer = context
            layer.opacity = 0.9 * (1 - eased)
            let start = CGPoint(x: center.x - 1.6 + CGFloat(bubble) * 1.2, y: center.y + 2.4)
            let diameter = 0.8 * (0.6 + 0.6 * eased)
            let spot = CGPoint(x: start.x, y: start.y - 1.1 * eased)
            layer.fill(GardenShapes.disc(spot, diameter: diameter), with: .color(GardenPalette.bubble))
        }
    }

    private func drawSteam(in context: GraphicsContext, around center: CGPoint) {
        for wisp in 0..<3 {
            let progress = GardenMotion.cycle(time, period: 5, offset: Double(wisp) * 1.3)
            let eased = GardenMotion.easeOut(progress)
            var layer = context
            layer.opacity = progress < 0.2 ? 0.35 * progress / 0.2 : 0.35 * (1 - (progress - 0.2) / 0.8)
            let start = CGPoint(x: center.x - 0.8 + CGFloat(wisp) * 1.6, y: center.y + 0.2)
            let spot = CGPoint(x: start.x + 0.72 * eased, y: start.y - 11.5 * eased)
            layer.fill(GardenShapes.disc(spot, diameter: 2.4 * (0.5 + 0.9 * eased)), with: .color(.white))
        }
    }

    private func drawDrips(in context: GraphicsContext, around center: CGPoint) {
        let colors = Gradient(colors: [Color(gardenHex: 0xCFE6F5), Color(gardenHex: 0x7DB5D8)])
        for drip in 0..<7 {
            let progress = GardenMotion.cycle(time, period: 1.1, offset: Double(drip) * 0.19)
            let fall = progress * progress
            var layer = context
            if progress < 0.15 {
                layer.opacity = progress / 0.15
            } else if progress > 0.85 {
                layer.opacity = (1 - progress) / 0.15
            }
            let left = center.x + CGFloat(drip % 3) * 1.1 - 1.1
            let top = center.y + 2 + CGFloat(drip % 2) * 0.6 + 1.57 * (-1.2 + 6.4 * fall)
            let rect = CGRect(x: left, y: top, width: 1.1, height: 1.57)
            layer.fill(
                Path(ellipseIn: rect),
                with: .linearGradient(colors, startPoint: CGPoint(x: rect.midX, y: rect.minY),
                                      endPoint: CGPoint(x: rect.midX, y: rect.maxY))
            )
        }
    }

    private func drawSparkles(in context: GraphicsContext, around center: CGPoint) {
        let spots = [
            CGPoint(x: center.x - 1.9, y: center.y - 0.9),
            CGPoint(x: center.x + 4.1, y: center.y + 0.1),
            CGPoint(x: center.x + 1.1, y: center.y + 4.1)
        ]
        for (index, spot) in spots.enumerated() {
            let shine = GardenMotion.pulse(GardenMotion.cycle(time, period: 1.8, offset: -0.37 * Double(index)))
            var layer = context
            layer.opacity = shine
            let diameter = 2.2 * (0.4 + 0.8 * shine)
            let glow = Gradient(stops: [
                Gradient.Stop(color: .white, location: 0),
                Gradient.Stop(color: GardenPalette.sunlight.opacity(0.9), location: 0.35),
                Gradient.Stop(color: GardenPalette.sunlight.opacity(0), location: 0.7)
            ])
            layer.fill(
                GardenShapes.disc(spot, diameter: diameter),
                with: .radialGradient(glow, center: spot, startRadius: 0, endRadius: diameter * 0.707)
            )
        }
    }
}

// MARK: - Previews
#Preview("Station extras") {
    GeometryReader { proxy in
        let viewport = GardenViewport(size: proxy.size)
        ZStack {
            GardenPalette.canvas
            StationStepExtras(viewport: viewport, time: 1.5, effect: .stir, spot: .bin)
            TossedScraps(
                viewport: viewport,
                time: 1.5,
                origin: ScenePoint(xUnits: 70, yUnits: 120),
                includesCarrot: true
            )
        }
    }
    .frame(width: 390, height: 780)
}
