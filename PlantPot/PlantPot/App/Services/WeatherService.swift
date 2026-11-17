import Foundation

/// Fetches today's weather from Open-Meteo (free, no account or key needed).
enum WeatherService {
    static func snapshot(latitude: Double, longitude: Double) async throws -> WeatherSnapshot {
        var parts = URLComponents(string: "https://api.open-meteo.com/v1/forecast")
        parts?.queryItems = [
            URLQueryItem(name: "latitude", value: String(latitude)),
            URLQueryItem(name: "longitude", value: String(longitude)),
            URLQueryItem(name: "current", value: "temperature_2m,weather_code"),
            URLQueryItem(name: "daily", value: "sunshine_duration,precipitation_probability_max"),
            URLQueryItem(name: "hourly", value: "weather_code"),
            URLQueryItem(name: "forecast_days", value: "2"),
            URLQueryItem(name: "timezone", value: "auto")
        ]
        guard let url = parts?.url else {
            throw URLError(.badURL)
        }
        // A short timeout so a dead network fails fast and can be retried, instead of spinning for a minute.
        let (data, _) = try await URLSession.shared.data(for: URLRequest(url: url, timeoutInterval: 10))
        let response = try JSONDecoder().decode(OpenMeteoResponse.self, from: data)
        let sunSeconds = response.daily.sunshine.first.flatMap { $0 } ?? 0
        let rainChance = response.daily.rainChance.dropFirst().first.flatMap { $0 } ?? 0
        let code = response.current.weatherCode
        return WeatherSnapshot(
            temperature: response.current.temperature,
            sunHours: sunSeconds / 3600,
            rainTomorrow: rainChance >= 50,
            stormTonight: stormTonight(codes: response.hourly.weatherCode),
            weatherCode: code
        )
    }

    /// Thunderstorm or heavy rain codes between 6 pm and midnight today.
    private static func stormTonight(codes: [Int?]) -> Bool {
        guard codes.count >= 24 else {
            return false
        }
        let evening = codes[18..<24].compactMap { $0 }
        return evening.contains { [65, 82, 95, 96, 99].contains($0) }
    }
}

// MARK: - Response

private struct OpenMeteoResponse: Decodable {
    let current: OpenMeteoCurrent
    let daily: OpenMeteoDaily
    let hourly: OpenMeteoHourly
}

private struct OpenMeteoCurrent: Decodable {
    let temperature: Double
    let weatherCode: Int?

    enum CodingKeys: String, CodingKey {
        case temperature = "temperature_2m"
        case weatherCode = "weather_code"
    }
}

private struct OpenMeteoDaily: Decodable {
    let sunshine: [Double?]
    let rainChance: [Double?]

    enum CodingKeys: String, CodingKey {
        case sunshine = "sunshine_duration"
        case rainChance = "precipitation_probability_max"
    }
}

private struct OpenMeteoHourly: Decodable {
    let weatherCode: [Int?]

    enum CodingKeys: String, CodingKey {
        case weatherCode = "weather_code"
    }
}
