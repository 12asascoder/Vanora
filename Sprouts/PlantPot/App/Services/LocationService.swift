import CoreLocation
import Foundation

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
        let marks = try await CLGeocoder().geocodeAddressString(query)
        guard let mark = marks.first, let location = mark.location else {
            throw LocationError.unavailable
        }
        return ResolvedPlace(
            city: mark.locality ?? query,
            region: mark.administrativeArea,
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude
        )
    }

    private func place(for location: CLLocation) async throws -> ResolvedPlace {
        let marks = try await CLGeocoder().reverseGeocodeLocation(location)
        let mark = marks.first
        return ResolvedPlace(
            city: mark?.locality ?? mark?.subAdministrativeArea ?? "Your area",
            region: mark?.administrativeArea,
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude
        )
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
