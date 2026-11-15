import SwiftUI

// MARK: - Atmosphere

/// Sky tint, extra clouds, rain streaks and storm flash layered over the outdoor garden.
///
/// Effects are intentionally strong — the garden art has a baked sunny sky, so subtle
/// washes disappear. Mood changes should read clearly from across the room.
struct GardenWeatherAtmosphere: View {
    let size: CGSize
    let mood: GardenWeatherMood
    let time: Double

    var body: some View {
        ZStack(alignment: .topLeading) {
            skyBand
            sceneTint
            if mood != .sunny {
                stormClouds
            }
            if mood == .rainy || mood == .stormy {
                GardenRainLayer(size: size, time: time, heavy: mood == .stormy)
            }
            if mood == .stormy {
                GardenLightningFlash(size: size, time: time)
            }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .allowsHitTesting(false)
        .animation(GardenAnim.weather, value: mood)
    }

    /// Solid colour band across the upper sky so weather reads above the illustration.
    private var skyBand: some View {
        LinearGradient(
            colors: bandColors,
            startPoint: .top,
            endPoint: .bottom
        )
        .frame(height: size.height * 0.42)
        .opacity(bandOpacity)
    }

    private var bandColors: [Color] {
        switch mood {
        case .sunny:
            return [
                Color(gardenHex: 0xFFE7A0).opacity(0.55),
                Color(gardenHex: 0xFFE7A0).opacity(0)
            ]
        case .cloudy:
            return [
                Color(gardenHex: 0x9AA8B8).opacity(0.78),
                Color(gardenHex: 0xC5D0DA).opacity(0.35),
                Color.clear
            ]
        case .rainy:
            return [
                Color(gardenHex: 0x6E8498).opacity(0.82),
                Color(gardenHex: 0x8FA3B4).opacity(0.45),
                Color.clear
            ]
        case .stormy:
            return [
                Color(gardenHex: 0x2A3140).opacity(0.88),
                Color(gardenHex: 0x4A5564).opacity(0.55),
                Color.clear
            ]
        }
    }

    private var bandOpacity: Double {
        switch mood {
        case .sunny: return 0.7
        case .cloudy, .rainy, .stormy: return 1
        }
    }

    /// Full-scene multiply so beds / trees pick up the weather too.
    private var sceneTint: some View {
        Rectangle()
            .fill(tintColor)
            .opacity(tintOpacity)
            .blendMode(.multiply)
    }

    private var tintColor: Color {
        switch mood {
        case .sunny: return Color.white
        case .cloudy: return Color(gardenHex: 0xD5DCE6)
        case .rainy: return Color(gardenHex: 0xB0C0D0)
        case .stormy: return Color(gardenHex: 0x8A93A2)
        }
    }

    private var tintOpacity: Double {
        switch mood {
        case .sunny: return 0
        case .cloudy: return 0.55
        case .rainy: return 0.65
        case .stormy: return 0.8
        }
    }

    private var stormClouds: some View {
        let count = mood == .stormy ? 6 : (mood == .rainy ? 5 : 4)
        return ZStack(alignment: .topLeading) {
            ForEach(0..<count, id: \.self) { index in
                cloud(index: index)
            }
        }
    }

    private func cloud(index: Int) -> some View {
        let widthShare: CGFloat = mood == .stormy ? 0.38 : 0.30
        let width = size.width * widthShare
        let height = width * 120 / 216
        let period = 70.0 + Double(index) * 22
        let progress = GardenMotion.cycle(time, period: period, offset: Double(index) * 35)
        let left = size.width * (-0.4 + 1.6 * progress)
        let top = size.height * (0.015 + 0.05 * CGFloat(index % 3))
        let dim: Double = mood == .stormy ? 0.95 : (mood == .rainy ? 0.85 : 0.7)
        return Image("garden-cloud")
            .resizable()
            .frame(width: width, height: height)
            .colorMultiply(mood == .stormy ? Color(gardenHex: 0x5A6572) : Color(gardenHex: 0xE8EEF4))
            .opacity(dim)
            .scaleEffect(x: mood == .stormy ? 1.2 : 1.05, y: mood == .stormy ? 1.15 : 1)
            .position(x: left + width / 2, y: top + height / 2)
    }
}

// MARK: - Rain

/// Diagonal rain streaks drawn in Canvas — no SpriteKit / particle dependencies.
struct GardenRainLayer: View {
    let size: CGSize
    let time: Double
    var heavy = false

    var body: some View {
        Canvas { context, canvasSize in
            // Cap count so 120 Hz displays stay light while rain still reads clearly.
            let drops = heavy ? 64 : 40
            for index in 0..<drops {
                let seed = Double(index) * 12.9898
                let xBase = fract(sin(seed) * 43758.5453) * canvasSize.width
                let speed = heavy ? 0.7 : 0.48
                let fall = fract(time * speed + Double(index) * 0.07)
                let dropY = fall * (canvasSize.height + 40) - 20
                let dropX = xBase + fall * canvasSize.width * 0.1
                var path = Path()
                path.move(to: CGPoint(x: dropX, y: dropY))
                path.addLine(to: CGPoint(x: dropX + 5, y: dropY + (heavy ? 18 : 13)))
                context.stroke(
                    path,
                    with: .color(Color.white.opacity(heavy ? 0.65 : 0.48)),
                    lineWidth: heavy ? 1.6 : 1.25
                )
            }
        }
        .frame(width: size.width, height: size.height)
        .allowsHitTesting(false)
    }

    private func fract(_ value: Double) -> Double {
        value - value.rounded(.down)
    }
}

// MARK: - Lightning

/// Occasional full-frame flash during storms.
struct GardenLightningFlash: View {
    let size: CGSize
    let time: Double

    var body: some View {
        let cycle = GardenMotion.cycle(time, period: 6.2, offset: 1.2)
        let bolt = cycle > 0.90 && cycle < 0.95
        let after = cycle > 0.955 && cycle < 0.98
        Rectangle()
            .fill(Color.white.opacity(bolt ? 0.65 : (after ? 0.28 : 0)))
            .frame(width: size.width, height: size.height)
            .blendMode(.plusLighter)
            .allowsHitTesting(false)
    }
}

// MARK: - Backdrop wash

extension GardenSkyBackdrop {
    /// Sky / grass fill that shifts with the weather mood.
    static func colors(for mood: GardenWeatherMood) -> (top: Color, bottom: Color) {
        switch mood {
        case .sunny:
            return (GardenPalette.skyTop, GardenPalette.grass)
        case .cloudy:
            return (Color(gardenHex: 0xC5CED8), Color(gardenHex: 0x7FA560))
        case .rainy:
            return (Color(gardenHex: 0x8FA3B4), Color(gardenHex: 0x628650))
        case .stormy:
            return (Color(gardenHex: 0x3A4454), Color(gardenHex: 0x4A6240))
        }
    }
}
