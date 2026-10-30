import Foundation
import SwiftUI

enum PlaceInsights {
    static func weatherLine(place: PlaceSnapshot?, weather: WeatherSnapshot?) -> String {
        guard let place else {
            return "Set your location for local weather and plant matches."
        }
        guard let weather else {
            return "\(place.displayName) · fetching local weather…"
        }
        let temp = Int(weather.temperatureC.rounded())
        return "\(temp)°C · \(weather.condition)"
    }

    static func localTimeText(weather: WeatherSnapshot?, place: PlaceSnapshot?) -> String {
        let zone = weather?.timeZone ?? place?.timeZone ?? .current
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.timeZone = zone
        formatter.dateFormat = "h:mm a"
        let stamp = formatter.string(from: weather?.localTime ?? Date())
        let city = place?.cityName.isEmpty == false ? place?.cityName : place?.displayName
        if let city, city.isEmpty == false {
            return "\(stamp) in \(city)"
        }
        return stamp
    }

    static func greeting(at date: Date = Date(), timeZone: TimeZone) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let hour = calendar.component(.hour, from: date)
        if hour < 12 { return "Good morning," }
        if hour < 17 { return "Good afternoon," }
        return "Good evening,"
    }

    static func growTip(
        place: PlaceSnapshot?,
        weather: WeatherSnapshot?,
        spaces: [GrowSpace]
    ) -> AttributedString {
        guard let place, let weather else {
            return AttributedString(
                "Add your real location to get weather-true plant picks for this hour."
            )
        }
        let headline = "\(place.cityName.isEmpty ? place.displayName : place.cityName) tip:"
        let body = advice(weather: weather, spaces: spaces, timeZone: weather.timeZone)
        var text = AttributedString("\(headline) \(body)")
        text.font = SproutTheme.Typeface.caption()
        if let range = text.range(of: headline) {
            text[range].font = SproutTheme.Typeface.captionBold()
        }
        return text
    }

    static func growDetail(place: PlaceSnapshot?, weather: WeatherSnapshot?) -> String {
        guard let weather else {
            return "Weather insights appear after GPS or a manual place is set."
        }
        let temp = Int(weather.temperatureC.rounded())
        let uvIndex = Int(weather.uvIndex.rounded())
        let climate = KoppenClimate.title(for: weather.climateZone)
        var parts = [
            localTimeText(weather: weather, place: place),
            "\(temp)°C · \(weather.humidityPercent)% humidity · UV \(uvIndex)",
            "\(weather.climateZone) · \(climate)"
        ]
        if let solar = weather.solarRadiation {
            parts.append(String(format: "Sunlight %.1f kWh/m²", solar))
        }
        if weather.source.isEmpty == false {
            parts.append(weather.source)
        }
        return parts.joined(separator: " • ")
    }

    private static func advice(weather: WeatherSnapshot, spaces: [GrowSpace], timeZone: TimeZone) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let hour = calendar.component(.hour, from: weather.localTime)
        let raining = (51...67).contains(weather.weatherCode) || (80...82).contains(weather.weatherCode)
        let hotAfternoon = hour >= 11 && hour <= 16 && weather.uvIndex >= 6
        let wantsBalcony = spaces.contains(.balcony) || spaces.isEmpty
        let wantsTerrace = spaces.contains(.terrace)
        let wantsOutdoor = spaces.contains(.outdoor)
        let wantsIndoor = spaces.contains(.indoor)

        if raining && (wantsOutdoor || wantsTerrace) {
            return "Rain is in the air locally — outdoor watering can wait."
        }
        if hotAfternoon && wantsBalcony {
            return "It's \(Int(weather.temperatureC.rounded()))°C with UV \(Int(weather.uvIndex.rounded())) now. "
                + "Balconies get harsh afternoon sun — we’ll prefer heat-tough picks."
        }
        if hotAfternoon && wantsTerrace {
            return "Terrace sun is strong at this local hour — pick heat-tough plants."
        }
        if hour < 10 && (wantsOutdoor || wantsTerrace) {
            return "Morning light is gentle here — outdoor and terrace plants can take sun before noon."
        }
        if wantsIndoor && weather.humidityPercent < 40 {
            return "Indoor air is dry (\(weather.humidityPercent)%). Humidity-loving plants will need extra misting."
        }
        if hour >= 18 {
            return "Sun is down locally — overnight warmth still shapes outdoor and terrace picks."
        }
        return "Local conditions are \(weather.condition.lowercased()) at \(Int(weather.temperatureC.rounded()))°C. "
            + "We’ll match plants to this hour and climate."
    }
}
