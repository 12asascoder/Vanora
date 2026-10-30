import Foundation

enum WeatherPhase: Equatable {
    case idle
    case loading
    case success
    case timeout
    case failure
    case cached
}

struct WeatherCacheRecord: Codable, Equatable {
    var weather: WeatherSnapshot
    var latitude: Double
    var longitude: Double
    var fetchedAt: Date
}

struct WeatherLoadMachine: Equatable {
    var phase: WeatherPhase = .idle
    var cache: WeatherCacheRecord?

    var snapshot: WeatherSnapshot? {
        cache?.weather
    }

    mutating func beginFetch(
        now: Date,
        latitude: Double,
        longitude: Double,
        force: Bool
    ) -> Bool {
        if force == false, let cache, isFresh(cache, at: now, latitude: latitude, longitude: longitude) {
            phase = .cached
            return false
        }
        if cache != nil {
            phase = .cached
        } else {
            phase = .loading
        }
        return true
    }

    mutating func finish(
        result: Result<WeatherSnapshot, AppNetworkError>,
        elapsed: TimeInterval,
        latitude: Double,
        longitude: Double,
        now: Date
    ) {
        switch result {
        case .success(let weather):
            cache = WeatherCacheRecord(
                weather: weather,
                latitude: latitude,
                longitude: longitude,
                fetchedAt: now
            )
            phase = .success
        case .failure(let error):
            if error == .cancelled {
                return
            }
            if cache != nil {
                phase = .cached
                return
            }
            if error == .timeout || elapsed >= SproutConfig.weatherTimeoutSeconds {
                phase = .timeout
            } else {
                phase = .failure
            }
        }
    }

    mutating func markTimedOutIfLoading() {
        if phase == .loading {
            phase = .timeout
        }
    }

    func line(placeName: String) -> String {
        switch phase {
        case .idle:
            return "Set your location for local weather and plant matches."
        case .loading:
            return "\(placeName) · fetching local weather…"
        case .success, .cached:
            if let weather = cache?.weather {
                let temp = Int(weather.temperatureC.rounded())
                return "\(temp)°C · \(weather.condition)"
            }
            return "\(placeName) · fetching local weather…"
        case .timeout, .failure:
            return "\(placeName) · weather unavailable"
        }
    }

    var canRetry: Bool {
        phase == .timeout || phase == .failure
    }

    private func isFresh(
        _ cache: WeatherCacheRecord,
        at now: Date,
        latitude: Double,
        longitude: Double
    ) -> Bool {
        let age = now.timeIntervalSince(cache.fetchedAt)
        let moved = Geo.distanceMeters(
            fromLatitude: cache.latitude,
            fromLongitude: cache.longitude,
            toLatitude: latitude,
            toLongitude: longitude
        )
        return age < SproutConfig.weatherCacheSeconds && moved < SproutConfig.weatherMoveMeters
    }
}

enum Geo {
    static func distanceMeters(
        fromLatitude: Double,
        fromLongitude: Double,
        toLatitude: Double,
        toLongitude: Double
    ) -> Double {
        let earth = 6_371_000.0
        let fromLat = fromLatitude * .pi / 180
        let toLat = toLatitude * .pi / 180
        let deltaLat = (toLatitude - fromLatitude) * .pi / 180
        let deltaLon = (toLongitude - fromLongitude) * .pi / 180
        let sinLat = sin(deltaLat / 2)
        let sinLon = sin(deltaLon / 2)
        let value = sinLat * sinLat + cos(fromLat) * cos(toLat) * sinLon * sinLon
        return 2 * earth * asin(min(1, sqrt(value)))
    }
}
