import CoreLocation
import WeatherKit

/// Today's weather from Apple WeatherKit. Switched off by `PlantPotFeatures.weatherKit`.
///
/// Needs the WeatherKit capability on the app's identifier. Maps WeatherKit's answer onto the same
/// `WeatherSnapshot` that Open-Meteo fills, so the rest of the app doesn't change.
enum WeatherKitService {
    static func snapshot(latitude: Double, longitude: Double) async throws -> WeatherSnapshot {
        let location = CLLocation(latitude: latitude, longitude: longitude)
        let (current, daily, hourly) = try await WeatherKit.WeatherService.shared.weather(
            for: location, including: .current, .daily, .hourly
        )
        let days = Array(daily.forecast.prefix(7))
        let tomorrowChance = days.dropFirst().first?.precipitationChance ?? 0
        return WeatherSnapshot(
            temperature: current.temperature.converted(to: .celsius).value,
            sunHours: sunHours(today: days.first, hourly: hourly.forecast),
            rainTomorrow: tomorrowChance >= 0.5,
            stormTonight: stormTonight(hourly.forecast),
            weatherCode: wmoCode(current.condition),
            weekLow: days.map { $0.lowTemperature.converted(to: .celsius).value }.min(),
            weekHigh: days.map { $0.highTemperature.converted(to: .celsius).value }.max()
        )
    }

    /// Daylight hours, trimmed by how cloudy the daylight hours are.
    private static func sunHours(today: DayWeather?, hourly: [HourWeather]) -> Double {
        guard let rise = today?.sun.sunrise, let set = today?.sun.sunset, set > rise else {
            return 0
        }
        let daylight = hourly.filter { $0.date >= rise && $0.date <= set }
        let cloud = daylight.isEmpty ? 0 : daylight.map(\.cloudCover).reduce(0, +) / Double(daylight.count)
        return set.timeIntervalSince(rise) / 3600 * (1 - cloud)
    }

    /// Thunderstorm or heavy rain between 6 pm and midnight today.
    private static func stormTonight(_ hours: [HourWeather]) -> Bool {
        let calendar = Calendar.current
        return hours.contains { hour in
            calendar.isDateInToday(hour.date) && calendar.component(.hour, from: hour.date) >= 18
                && wmoCode(hour.condition) >= 65 && wmoCode(hour.condition) != 71
        }
    }

    /// The nearest Open-Meteo (WMO) code, because the garden scene is drawn from those codes.
    private static func wmoCode(_ condition: WeatherCondition) -> Int {
        switch condition {
        case .clear, .mostlyClear, .hot:
            return 0
        case .partlyCloudy:
            return 2
        case .foggy, .haze, .smoky:
            return 45
        case .drizzle, .freezingDrizzle:
            return 51
        case .rain, .sunShowers:
            return 61
        case .heavyRain:
            return 65
        case .snow, .flurries, .sunFlurries, .sleet, .wintryMix, .heavySnow, .blizzard, .blowingSnow:
            return 71
        case .thunderstorms, .isolatedThunderstorms, .scatteredThunderstorms, .strongStorms,
             .tropicalStorm, .hurricane:
            return 95
        default:
            return 3
        }
    }
}
