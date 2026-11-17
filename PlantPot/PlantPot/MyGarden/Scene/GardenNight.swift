import SwiftUI

// MARK: - Time of day

enum GardenTimeOfDay {
    /// Night from 7 pm to 6 am on the phone's clock.
    /// ponytail: fixed hours; switch to Open-Meteo `daily=sunrise,sunset` if it should follow the seasons.
    static func isNight(_ date: Date = .now) -> Bool {
        #if DEBUG
        // Demo override from the scheme: GARDEN_NIGHT=1 forces night, 0 forces day.
        if let forced = ProcessInfo.processInfo.environment["GARDEN_NIGHT"] {
            return forced == "1"
        }
        #endif
        let hour = Calendar.current.component(.hour, from: date)
        return hour >= 19 || hour < 6
    }

    static let nightSky = Color(gardenHex: 0x1E2A48)

    /// Deep blue the garden art is multiplied by at night — darker under heavier weather,
    /// so a clear night, an overcast night and a stormy night still look different.
    static func nightTint(for weather: GardenWeatherMood) -> Color {
        switch weather {
        case .sunny: return Color(gardenHex: 0x6676A8)
        case .cloudy: return Color(gardenHex: 0x5D6890)
        case .rainy: return Color(gardenHex: 0x535E7E)
        case .stormy: return Color(gardenHex: 0x454D66)
        }
    }
}

// MARK: - Night sky

/// Moon with a soft halo and gently twinkling stars, drawn where the sun glow sits by day.
struct GardenNightSky: View {
    let size: CGSize
    let time: Double

    /// Star positions as shares of the sky (x, y) — fixed so they don't jump between frames.
    private static let stars: [(CGFloat, CGFloat)] = [
        (0.08, 0.16), (0.18, 0.21), (0.27, 0.14), (0.36, 0.19), (0.45, 0.13), (0.52, 0.22),
        (0.60, 0.16), (0.92, 0.26), (0.97, 0.15), (0.14, 0.25), (0.40, 0.24), (0.68, 0.25)
    ]

    var body: some View {
        let moon = size.width * 0.085
        ZStack(alignment: .topLeading) {
            ForEach(Self.stars.indices, id: \.self) { index in
                let star = Self.stars[index]
                let twinkle = GardenMotion.breathe(time, period: 2.4 + Double(index % 4) * 0.7)
                Circle()
                    .fill(Color.white)
                    .frame(width: index.isMultiple(of: 3) ? 3 : 2, height: index.isMultiple(of: 3) ? 3 : 2)
                    .opacity(0.45 + 0.55 * twinkle)
                    .position(x: size.width * star.0, y: size.height * star.1)
            }
            Circle()
                .fill(Color(gardenHex: 0xFFF6D8).opacity(0.25))
                .frame(width: moon * 2.6, height: moon * 2.6)
                .blur(radius: moon * 0.4)
                .position(x: size.width * 0.8, y: size.height * 0.2)
            Circle()
                .fill(Color(gardenHex: 0xFFF6D8))
                .frame(width: moon, height: moon)
                .overlay(
                    Circle()
                        .fill(Color(gardenHex: 0xE9DDB8).opacity(0.6))
                        .frame(width: moon * 0.22, height: moon * 0.22)
                        .offset(x: -moon * 0.15, y: moon * 0.1)
                )
                .position(x: size.width * 0.8, y: size.height * 0.2)
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .allowsHitTesting(false)
    }
}
