import Foundation

enum PlaceSource: String, Codable {
    case gps
    case manual
}

struct PlaceSnapshot: Hashable, Codable {
    var latitude: Double
    var longitude: Double
    var cityName: String
    var region: String
    var country: String
    var countryCode: String
    var timeZoneIdentifier: String
    var source: PlaceSource

    var displayName: String {
        let city = cityName.trimmingCharacters(in: .whitespacesAndNewlines)
        if city.isEmpty {
            return "Your place"
        }
        if countryCode.isEmpty == false {
            return "\(city), \(countryCode)"
        }
        return city
    }

    var hasCoordinates: Bool {
        abs(latitude) > 0.01 || abs(longitude) > 0.01
    }

    var timeZone: TimeZone {
        TimeZone(identifier: timeZoneIdentifier) ?? .current
    }
}

struct WeatherSnapshot: Hashable, Codable {
    var temperatureC: Double
    var humidityPercent: Int
    var condition: String
    var weatherCode: Int
    var uvIndex: Double
    var isDay: Bool
    var localTime: Date
    var timeZoneIdentifier: String
    var sunrise: Date?
    var sunset: Date?
    var solarRadiation: Double?
    var climateZone: String
    var source: String

    var timeZone: TimeZone {
        TimeZone(identifier: timeZoneIdentifier) ?? .current
    }
}
