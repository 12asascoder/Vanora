import SwiftUI

/// Animated sky accents clipped inside the living-room window.
struct GardenWindowWeather: View {
    let size: CGSize
    let weather: GardenWeatherMood
    let time: Double

    var body: some View {
        ZStack {
            switch weather {
            case .sunny:
                sunny
            case .cloudy:
                cloudy
            case .rainy:
                rainy(heavy: false)
            case .stormy:
                rainy(heavy: true)
                stormFlash
            }
        }
        .frame(width: size.width, height: size.height)
        .allowsHitTesting(false)
    }

    private var sunny: some View {
        let pulse = GardenMotion.breathe(time, period: 4.5)
        return ZStack {
            Circle()
                .fill(Color(gardenHex: 0xFFE08A).opacity(0.35 + 0.25 * pulse))
                .frame(width: 56 + 10 * pulse, height: 56 + 10 * pulse)
                .blur(radius: 8)
                .offset(x: size.width * 0.22, y: -size.height * 0.22)
            Circle()
                .fill(Color(gardenHex: 0xFFE08A))
                .frame(width: 30, height: 30)
                .overlay(Circle().stroke(Color.white.opacity(0.65), lineWidth: 2))
                .scaleEffect(0.92 + 0.12 * pulse)
                .offset(x: size.width * 0.22, y: -size.height * 0.22)
        }
    }

    private var cloudy: some View {
        ZStack {
            driftingCloud(width: 64, period: 14, offset: 0, topShare: 0.18)
            driftingCloud(width: 48, period: 18, offset: 5, topShare: 0.32)
        }
    }

    private func rainy(heavy: Bool) -> some View {
        ZStack {
            driftingCloud(width: heavy ? 72 : 60, period: 16, offset: 1, topShare: 0.16)
                .colorMultiply(heavy ? Color(gardenHex: 0x6A7380) : .white)
            driftingCloud(width: 50, period: 12, offset: 7, topShare: 0.28)
                .colorMultiply(heavy ? Color(gardenHex: 0x7A8490) : .white)
            Canvas { context, canvasSize in
                let drops = heavy ? 28 : 18
                for index in 0..<drops {
                    let seed = Double(index) * 17.13
                    let xBase = fract(sin(seed) * 43758.5453) * canvasSize.width
                    let speed = heavy ? 1.1 : 0.75
                    let fall = fract(time * speed + Double(index) * 0.09)
                    let dropY = fall * (canvasSize.height + 16) - 8
                    let dropX = xBase + fall * 8
                    var path = Path()
                    path.move(to: CGPoint(x: dropX, y: dropY))
                    path.addLine(to: CGPoint(x: dropX + 3, y: dropY + (heavy ? 12 : 9)))
                    context.stroke(
                        path,
                        with: .color(Color.white.opacity(heavy ? 0.75 : 0.55)),
                        lineWidth: heavy ? 1.4 : 1.1
                    )
                }
            }
        }
    }

    private var stormFlash: some View {
        let cycle = GardenMotion.cycle(time, period: 5.5, offset: 0.8)
        let bolt = cycle > 0.88 && cycle < 0.93
        return Rectangle()
            .fill(Color.white.opacity(bolt ? 0.55 : 0))
            .blendMode(.plusLighter)
    }

    private func driftingCloud(
        width: CGFloat,
        period: Double,
        offset: Double,
        topShare: CGFloat
    ) -> some View {
        let progress = GardenMotion.cycle(time, period: period, offset: offset)
        let left = size.width * (-0.25 + 1.4 * progress)
        return Image("garden-cloud")
            .resizable()
            .frame(width: width, height: width * 0.55)
            .opacity(0.92)
            .position(x: left, y: size.height * topShare)
    }

    private func fract(_ value: Double) -> Double {
        value - value.rounded(.down)
    }
}
