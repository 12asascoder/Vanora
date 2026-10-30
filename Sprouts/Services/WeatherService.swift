import Foundation
import os

final class WeatherService {
    private let client: SproutHTTPClient

    init(client: SproutHTTPClient = .shared) {
        self.client = client
    }

    func fetch(place: PlaceSnapshot) async throws -> WeatherSnapshot {
        guard let url = Self.openMeteoURL(for: place) else {
            throw AppNetworkError.unknown
        }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = SproutConfig.weatherTimeoutSeconds
        let started = Date()
        let (data, response) = try await client.data(for: request, retry: true)
        let duration = Date().timeIntervalSince(started)
        SproutLog.weather.info(
            "open-meteo status=\(response.statusCode) duration=\(duration, format: .fixed(precision: 3))"
        )
        do {
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            let decoded = try decoder.decode(OpenMeteoResponse.self, from: data)
            return decoded.snapshot(
                latitude: place.latitude,
                fallbackZone: place.timeZoneIdentifier,
                countryCode: place.countryCode
            )
        } catch {
            SproutLog.weather.error("open-meteo decode failed")
            throw AppNetworkError.decoding
        }
    }

    func enrich(_ weather: WeatherSnapshot, place: PlaceSnapshot) async -> WeatherSnapshot {
        var copy = weather
        if copy.solarRadiation == nil {
            copy.solarRadiation = await nasaSolarRadiation(
                latitude: place.latitude,
                longitude: place.longitude
            )
        }
        if copy.climateZone.isEmpty {
            copy.climateZone = KoppenClimate.zone(
                latitude: place.latitude,
                temperatureC: copy.temperatureC,
                humidity: copy.humidityPercent,
                countryCode: place.countryCode
            )
        }
        return copy
    }

    private static func openMeteoURL(for place: PlaceSnapshot) -> URL? {
        var parts = URLComponents(string: "https://api.open-meteo.com/v1/forecast")
        parts?.queryItems = [
            URLQueryItem(name: "latitude", value: String(place.latitude)),
            URLQueryItem(name: "longitude", value: String(place.longitude)),
            URLQueryItem(
                name: "current",
                value: "temperature_2m,relative_humidity_2m,weather_code,is_day,uv_index,shortwave_radiation"
            ),
            URLQueryItem(name: "daily", value: "sunrise,sunset,uv_index_max"),
            URLQueryItem(name: "forecast_days", value: "1"),
            URLQueryItem(name: "timezone", value: "auto")
        ]
        return parts?.url
    }

    private func nasaSolarRadiation(latitude: Double, longitude: Double) async -> Double? {
        let end = Date()
        guard let start = Calendar(identifier: .gregorian).date(byAdding: .day, value: -3, to: end) else {
            return nil
        }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyyMMdd"
        var parts = URLComponents(string: "https://power.larc.nasa.gov/api/temporal/daily/point")
        parts?.queryItems = [
            URLQueryItem(name: "parameters", value: "ALLSKY_SFC_SW_DWN"),
            URLQueryItem(name: "community", value: "AG"),
            URLQueryItem(name: "longitude", value: String(longitude)),
            URLQueryItem(name: "latitude", value: String(latitude)),
            URLQueryItem(name: "start", value: formatter.string(from: start)),
            URLQueryItem(name: "end", value: formatter.string(from: end)),
            URLQueryItem(name: "format", value: "JSON")
        ]
        guard let url = parts?.url else {
            return nil
        }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = SproutConfig.weatherTimeoutSeconds
        do {
            let (data, response) = try await client.data(for: request, retry: false)
            guard response.statusCode == 200 else {
                return nil
            }
            return try JSONDecoder().decode(NASAPowerResponse.self, from: data).averageRadiation
        } catch {
            SproutLog.weather.error("nasa radiation skipped")
            return nil
        }
    }
}

enum KoppenClimate {
    static func zone(latitude: Double, temperatureC: Double, humidity: Int, countryCode: String) -> String {
        let absLat = abs(latitude)
        if absLat < 23.5 && temperatureC >= 18 {
            if countryCode == "IN" {
                return humidity >= 70 ? "Am" : "Aw"
            }
            return humidity >= 75 ? "Af" : "Aw"
        }
        if absLat < 35 && temperatureC >= 22 {
            return humidity < 45 ? "BSh" : "Cwa"
        }
        if temperatureC < 10 {
            return "Cfb"
        }
        return humidity < 40 ? "BSk" : "Cfa"
    }

    static func title(for code: String) -> String {
        switch code {
        case "Af": return "Tropical rainforest"
        case "Am": return "Tropical monsoon"
        case "Aw": return "Tropical savanna"
        case "BSh": return "Hot semi-arid"
        case "BSk": return "Cold semi-arid"
        case "Cwa": return "Humid subtropical"
        case "Cfa": return "Humid subtropical"
        case "Cfb": return "Oceanic"
        default: return "Local climate"
        }
    }
}

private struct OpenMeteoResponse: Decodable {
    var timezone: String?
    var current: OpenMeteoCurrent?
    var daily: OpenMeteoDaily?

    func snapshot(latitude: Double, fallbackZone: String, countryCode: String) -> WeatherSnapshot {
        let zoneID = timezone ?? fallbackZone
        let zone = TimeZone(identifier: zoneID) ?? .current
        let temp = current?.temperature2m ?? 0
        let humidity = current?.relativeHumidity2m ?? 0
        let code = current?.weatherCode ?? 0
        let uvIndex = current?.uvIndex ?? daily?.uvIndexMax?.first ?? 0
        return WeatherSnapshot(
            temperatureC: temp,
            humidityPercent: humidity,
            condition: OpenMeteoCondition.label(code),
            weatherCode: code,
            uvIndex: uvIndex,
            isDay: (current?.isDay ?? 1) == 1,
            localTime: OpenMeteoCondition.date(current?.time, timeZone: zone) ?? Date(),
            timeZoneIdentifier: zoneID,
            sunrise: OpenMeteoCondition.date(daily?.sunrise?.first, timeZone: zone),
            sunset: OpenMeteoCondition.date(daily?.sunset?.first, timeZone: zone),
            solarRadiation: current?.shortwaveRadiation,
            climateZone: KoppenClimate.zone(
                latitude: latitude,
                temperatureC: temp,
                humidity: humidity,
                countryCode: countryCode
            ),
            source: "Open-Meteo"
        )
    }
}

private struct OpenMeteoCurrent: Decodable {
    var time: String?
    var temperature2m: Double?
    var relativeHumidity2m: Int?
    var weatherCode: Int?
    var isDay: Int?
    var uvIndex: Double?
    var shortwaveRadiation: Double?
}

private struct OpenMeteoDaily: Decodable {
    var sunrise: [String]?
    var sunset: [String]?
    var uvIndexMax: [Double]?
}

private enum OpenMeteoCondition {
    static func label(_ code: Int) -> String {
        switch code {
        case 0: return "Clear"
        case 1, 2: return "Partly cloudy"
        case 3: return "Overcast"
        case 45, 48: return "Fog"
        case 51, 53, 55, 56, 57: return "Drizzle"
        case 61, 63, 65, 66, 67, 80, 81, 82: return "Rain"
        case 71, 73, 75, 77, 85, 86: return "Snow"
        case 95, 96, 99: return "Thunderstorm"
        default: return "Mixed skies"
        }
    }

    static func date(_ raw: String?, timeZone: TimeZone) -> Date? {
        guard let raw, raw.isEmpty == false else {
            return nil
        }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = timeZone
        formatter.dateFormat = raw.contains("T") ? "yyyy-MM-dd'T'HH:mm" : "yyyy-MM-dd"
        return formatter.date(from: raw)
    }
}

private struct NASAPowerResponse: Decodable {
    var properties: NASAPowerProperties?

    var averageRadiation: Double? {
        let values = properties?.parameter?.radiation?.values.filter { $0 >= 0 } ?? []
        guard values.isEmpty == false else {
            return nil
        }
        return values.reduce(0, +) / Double(values.count)
    }
}

private struct NASAPowerProperties: Decodable {
    var parameter: NASAPowerParameter?
}

private struct NASAPowerParameter: Decodable {
    var radiation: [String: Double]?

    enum CodingKeys: String, CodingKey {
        case radiation = "ALLSKY_SFC_SW_DWN"
    }
}
