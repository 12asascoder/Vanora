import SwiftUI

// MARK: - Sky

/// A drifting cloud: share of scene width, height from the top, and loop length.
struct GardenCloudSpec: Identifiable, Sendable {
    let widthShare: CGFloat
    let topShare: CGFloat
    let period: Double
    let offset: Double

    var id: Double { period }
}

/// Glowing sun and slow clouds.
struct GardenSkyLife: View {
    let size: CGSize
    let time: Double
    var weather: GardenWeatherMood = .sunny
    var isNight = false

    private static let clouds = [
        GardenCloudSpec(widthShare: 0.22, topShare: 0.04, period: 120, offset: 0),
        GardenCloudSpec(widthShare: 0.16, topShare: 0.10, period: 180, offset: 70),
        GardenCloudSpec(widthShare: 0.13, topShare: 0.02, period: 240, offset: 180)
    ]

    var body: some View {
        ZStack(alignment: .topLeading) {
            if isNight {
                if weather == .sunny || weather == .cloudy {
                    GardenNightSky(size: size, time: time)
                }
            } else if weather == .sunny || weather == .cloudy {
                sunGlow
            }
            ForEach(Self.clouds) { cloud in
                cloudView(cloud)
            }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .allowsHitTesting(false)
        .animation(GardenAnim.weather, value: weather)
    }

    private var sunGlow: some View {
        let diameter = size.width * 0.3
        let amount = GardenMotion.breathe(time, period: 6)
        let sunStrength: Double = weather == .sunny ? 1 : 0.35
        let glow = Gradient(stops: [
            Gradient.Stop(color: Color.white.opacity(0.9 * sunStrength), location: 0),
            Gradient.Stop(color: GardenPalette.sunlight.opacity(sunStrength), location: 0.4),
            Gradient.Stop(color: GardenPalette.sunlight.opacity(0), location: 0.7)
        ])
        return Circle()
            .fill(RadialGradient(gradient: glow, center: .center, startRadius: 0, endRadius: diameter * 0.707))
            .frame(width: diameter, height: diameter)
            .scaleEffect(0.92 + 0.18 * amount)
            .opacity((0.8 + 0.2 * amount) * sunStrength)
            .position(x: size.width * 0.69 + diameter / 2, y: diameter / 2 - size.height * 0.04)
    }

    private func cloudView(_ cloud: GardenCloudSpec) -> some View {
        let width = size.width * cloud.widthShare
        let height = width * 120 / 216
        let progress = GardenMotion.cycle(time, period: cloud.period, offset: cloud.offset)
        let left = size.width * (-0.3 + 1.4 * progress)
        let hideFairWeather = weather == .sunny
        return Image("garden-cloud")
            .resizable()
            .frame(width: width, height: height)
            .opacity(hideFairWeather ? 0.55 : 0.9)
            .position(x: left + width / 2, y: size.height * cloud.topShare + height / 2)
    }
}

/// Soft warm light falling across the garden.
struct GardenSunBeam: View {
    let size: CGSize
    let time: Double
    var weather: GardenWeatherMood = .sunny

    var body: some View {
        let strength: Double = {
            switch weather {
            case .sunny: return 1
            case .cloudy: return 0.35
            case .rainy, .stormy: return 0
            }
        }()
        let light = Gradient(stops: [
            Gradient.Stop(color: GardenPalette.sunlight.opacity(0.3 * strength), location: 0),
            Gradient.Stop(color: GardenPalette.sunlight.opacity(0), location: 0.8)
        ])
        GardenBeamShape()
            .fill(LinearGradient(gradient: light, startPoint: .top, endPoint: .bottom))
            .frame(width: size.width, height: size.height)
            .opacity((0.55 + 0.45 * GardenMotion.breathe(time, period: 6)) * strength)
            .allowsHitTesting(false)
            .animation(GardenAnim.weather, value: weather)
    }
}

/// The wedge of light from the sun, in shares of the scene size.
struct GardenBeamShape: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + rect.width * 0.84, y: rect.minY + rect.height * 0.04))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.053))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.58, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.10, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
