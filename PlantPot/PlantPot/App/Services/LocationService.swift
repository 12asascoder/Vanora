import CoreLocation
import Foundation
import MapKit

/// A city resolved from the device location or typed by the user.
struct ResolvedPlace: Equatable, Sendable {
    var city: String
    var region: String?
    var latitude: Double
    var longitude: Double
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

    /// Looks up a typed city name.
    func place(named query: String) async throws -> ResolvedPlace {
        guard let request = MKGeocodingRequest(addressString: query) else {
            throw LocationError.unavailable
        }
        let items = try await request.mapItems
        guard let item = items.first else {
            throw LocationError.unavailable
        }
        let coordinate = item.location.coordinate
        return ResolvedPlace(
            city: cityName(from: item) ?? query,
            region: regionName(from: item),
            latitude: coordinate.latitude,
            longitude: coordinate.longitude
        )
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
