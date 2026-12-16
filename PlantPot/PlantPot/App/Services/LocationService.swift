import CoreLocation
import Foundation
import MapKit

/// A city resolved from the device location or typed by the user.
struct ResolvedPlace: Hashable, Sendable {
    var city: String
    var region: String?
    var latitude: Double
    var longitude: Double
    var country: String?

    /// "Dwarka, National Capital Territory of Delhi, India", to tell same-named towns apart.
    var label: String { [city, region, country].compactMap { $0 }.joined(separator: ", ") }
}

private struct GeocodingResponse: Decodable {
    struct Result: Decodable {
        let name: String
        let latitude: Double
        let longitude: Double
        let admin1: String?
        let country: String?
    }

    let results: [Result]?
}

enum LocationError: Error {
    case denied
    case unavailable
}

/// Asks for approximate location once and turns it into a city name.
@MainActor
final class LocationService: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var continuation: CheckedContinuation<CLLocation, Error>?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyReduced
    }

    /// Requests permission if needed, then finds the city.
    func currentPlace() async throws -> ResolvedPlace {
        let location = try await requestLocation()
        return try await place(for: location)
    }

    /// Every town matching a typed name, from Open-Meteo's geocoder (the same free service as the weather).
    /// Apple's geocoder returns one guess, so "Dwarka" in Delhi came back as Dwarka in Gujarat.
    func places(named query: String) async throws -> [ResolvedPlace] {
        let found = try await openMeteoPlaces(named: query)
        if found.isEmpty == false {
            return found
        }
        // Open-Meteo only knows Latin spellings. Apple's geocoder reads "द्वारका" too: ask it for the
        // name, then search that name so same-named towns can still be told apart.
        guard let item = try? await MKGeocodingRequest(addressString: query)?.mapItems.first else {
            throw LocationError.unavailable
        }
        if let name = cityName(from: item), Self.folded(name) != Self.folded(query) {
            let named = try await openMeteoPlaces(named: name)
            if named.isEmpty == false {
                return named
            }
        }
        return [ResolvedPlace(
            city: cityName(from: item) ?? query,
            region: regionName(from: item),
            latitude: item.location.coordinate.latitude,
            longitude: item.location.coordinate.longitude
        )]
    }

    private func openMeteoPlaces(named query: String) async throws -> [ResolvedPlace] {
        var parts = URLComponents(string: "https://geocoding-api.open-meteo.com/v1/search")
        parts?.queryItems = [
            URLQueryItem(name: "name", value: query),
            URLQueryItem(name: "count", value: "10"),
            URLQueryItem(name: "language", value: "en")
        ]
        guard let url = parts?.url else {
            throw LocationError.unavailable
        }
        let (data, _) = try await URLSession.shared.data(for: URLRequest(url: url, timeoutInterval: 10))
        let results = try JSONDecoder().decode(GeocodingResponse.self, from: data).results ?? []
        // Exact name matches first ("Dwarka", not "Dwarkapur"); fall back to whatever was found.
        let key = Self.folded(query)
        let exact = results.filter { Self.folded($0.name) == key }
        let places = (exact.isEmpty ? results : exact).prefix(6).map { result in
            ResolvedPlace(
                city: result.name,
                region: result.admin1,
                latitude: result.latitude,
                longitude: result.longitude,
                country: result.country
            )
        }
        return Array(places)
    }

    private static func folded(_ text: String) -> String {
        text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil)
            .trimmingCharacters(in: .whitespaces)
    }

    private func place(for location: CLLocation) async throws -> ResolvedPlace {
        guard let request = MKReverseGeocodingRequest(location: location) else {
            throw LocationError.unavailable
        }
        let items = try await request.mapItems
        guard let item = items.first else {
            throw LocationError.unavailable
        }
        return ResolvedPlace(
            city: cityName(from: item) ?? "Your area",
            region: regionName(from: item),
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude
        )
    }

    private func cityName(from item: MKMapItem) -> String? {
        if let city = item.addressRepresentations?.cityName, city.isEmpty == false {
            return city
        }
        if let name = item.name, name.isEmpty == false {
            return name
        }
        return item.address?.shortAddress
    }

    private func regionName(from item: MKMapItem) -> String? {
        item.addressRepresentations?.regionName
    }

    private func requestLocation() async throws -> CLLocation {
        let status = manager.authorizationStatus
        if status == .denied || status == .restricted {
            throw LocationError.denied
        }
        return try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            if manager.authorizationStatus == .notDetermined {
                manager.requestWhenInUseAuthorization()
            } else {
                manager.requestLocation()
            }
        }
    }

    // MARK: - CLLocationManagerDelegate

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Task { @MainActor in
            self.handleAuthorization(status)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else {
            return
        }
        Task { @MainActor in
            self.finish(with: .success(location))
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in
            self.finish(with: .failure(LocationError.unavailable))
        }
    }

    private func handleAuthorization(_ status: CLAuthorizationStatus) {
        guard continuation != nil else {
            return
        }
        switch status {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        case .denied, .restricted:
            finish(with: .failure(LocationError.denied))
        default:
            return
        }
    }

    private func finish(with result: Result<CLLocation, Error>) {
        continuation?.resume(with: result)
        continuation = nil
    }
}
