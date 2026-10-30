import CoreLocation
import Foundation
import os
import MapKit

enum LocationStatus: Equatable {
    case notDetermined
    case allowed
    case denied
    case reducedAccuracy
}

@Observable
final class LocationService: NSObject, CLLocationManagerDelegate {
    var status: LocationStatus = .notDetermined
    var place: PlaceSnapshot?
    var weather: WeatherSnapshot?
    var isUpdating = false
    var errorMessage: String?
    var weatherMachine = WeatherLoadMachine()

    var cityName: String {
        place?.displayName ?? "Your place"
    }

    var weatherLine: String {
        weatherMachine.line(placeName: place == nil ? "Your place" : cityName)
    }

    var canRetryWeather: Bool {
        weatherMachine.canRetry
    }

    var localTimeZone: TimeZone {
        weather?.timeZone ?? place?.timeZone ?? .current
    }

    let weatherService: WeatherService
    var weatherTask: Task<Void, Never>?

    private let manager = CLLocationManager()
    private var updatesTask: Task<Void, Never>?
    private var lastGeocoded: CLLocation?

    init(weatherService: WeatherService = WeatherService()) {
        self.weatherService = weatherService
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        refreshStatus(manager.authorizationStatus)
        loadWeatherCache()
        if status == .allowed || status == .reducedAccuracy {
            startLiveUpdates()
        }
    }

    func requestWhenInUse() {
        manager.requestWhenInUseAuthorization()
        if status == .allowed || status == .reducedAccuracy {
            startLiveUpdates()
        }
    }

    func startIfNeeded() async {
        refreshStatus(manager.authorizationStatus)
        if status == .allowed || status == .reducedAccuracy {
            startLiveUpdates()
        } else if status == .denied {
            await loadWeatherForSavedPlace(force: false)
        }
        if let place, weatherMachine.snapshot == nil {
            await loadWeather(for: place, force: false)
        }
    }

    func requestAndResolve() async {
        isUpdating = true
        errorMessage = nil
        manager.requestWhenInUseAuthorization()
        for _ in 0..<25 where status == .notDetermined {
            try? await Task.sleep(for: .milliseconds(200))
        }
        if status == .denied {
            isUpdating = false
            await loadWeatherForSavedPlace(force: false)
            if place?.hasCoordinates != true {
                errorMessage = AppNetworkError.locationDenied.userMessage
            }
            return
        }
        startLiveUpdates()
        let deadline = Date().addingTimeInterval(12)
        while Date() < deadline {
            if place?.hasCoordinates == true {
                isUpdating = false
                return
            }
            try? await Task.sleep(for: .milliseconds(250))
        }
        if place?.hasCoordinates != true {
            errorMessage = "We could not read GPS. Enter a place manually."
        }
        isUpdating = false
    }

    func apply(_ incoming: PlaceSnapshot) async {
        isUpdating = true
        errorMessage = nil
        var resolved = incoming
        if resolved.timeZoneIdentifier.isEmpty {
            resolved.timeZoneIdentifier = TimeZone.current.identifier
        }
        place = resolved
        await loadWeather(for: resolved, force: true)
        isUpdating = false
    }

    func restore(place: PlaceSnapshot?) {
        guard let place, place.hasCoordinates else {
            return
        }
        self.place = place
        Task {
            await loadWeather(for: place, force: false)
        }
        if status == .allowed || status == .reducedAccuracy {
            startLiveUpdates()
        }
    }

    func retryWeather() async {
        guard let place else {
            return
        }
        await loadWeather(for: place, force: true)
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        refreshStatus(manager.authorizationStatus)
        SproutLog.location.info("authorization status=\(String(describing: self.status), privacy: .public)")
        if status == .allowed || status == .reducedAccuracy {
            startLiveUpdates()
        } else if status == .denied {
            updatesTask?.cancel()
            updatesTask = nil
            Task {
                await self.loadWeatherForSavedPlace(force: false)
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else {
            return
        }
        Task {
            await applyGPS(location)
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        SproutLog.location.error("location failed \(error.localizedDescription, privacy: .public)")
        if place?.hasCoordinates != true {
            errorMessage = "Local weather unavailable until a place is set."
        }
    }

    private func startLiveUpdates() {
        if updatesTask != nil {
            return
        }
        updatesTask = Task { [weak self] in
            guard let self else {
                return
            }
            do {
                for try await update in CLLocationUpdate.liveUpdates() {
                    if Task.isCancelled {
                        break
                    }
                    if update.authorizationDenied {
                        await self.handleDenied()
                        break
                    }
                    if let location = update.location {
                        await self.applyGPS(location)
                    }
                }
            } catch {
                if AppErrorMapper.isCancellation(error) == false {
                    SproutLog.location.error("liveUpdates \(error.localizedDescription, privacy: .public)")
                }
            }
        }
    }

    private func handleDenied() async {
        status = .denied
        updatesTask?.cancel()
        updatesTask = nil
        await loadWeatherForSavedPlace(force: false)
        if place?.hasCoordinates != true {
            errorMessage = AppNetworkError.locationDenied.userMessage
        }
    }

    private func applyGPS(_ location: CLLocation) async {
        let moved = lastGeocoded.map { location.distance(from: $0) } ?? .greatestFiniteMagnitude
        var snapshot = place
        if snapshot == nil || moved > 150 {
            snapshot = await reverseGeocode(location) ?? coordinatePlace(location)
            lastGeocoded = location
            SproutLog.location.info(
                "reverse geocode city=\(snapshot?.cityName ?? "", privacy: .public)"
            )
        }
        guard let snapshot else {
            return
        }
        place = snapshot
        await loadWeather(for: snapshot, force: false)
    }

    private func reverseGeocode(_ location: CLLocation) async -> PlaceSnapshot? {
        guard let request = MKReverseGeocodingRequest(location: location) else {
            return nil
        }
        do {
            let items = try await request.mapItems
            guard let item = items.first else {
                return nil
            }
            let city = item.addressRepresentations?.cityName ?? ""
            return PlaceSnapshot(
                latitude: location.coordinate.latitude,
                longitude: location.coordinate.longitude,
                cityName: city,
                region: "",
                country: "",
                countryCode: countryCodeHint(for: city),
                timeZoneIdentifier: TimeZone.current.identifier,
                source: .gps
            )
        } catch {
            SproutLog.location.error("reverse geocode failed")
            return nil
        }
    }

    private func coordinatePlace(_ location: CLLocation) -> PlaceSnapshot {
        PlaceSnapshot(
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude,
            cityName: place?.cityName ?? "Your place",
            region: place?.region ?? "",
            country: place?.country ?? "",
            countryCode: place?.countryCode ?? "",
            timeZoneIdentifier: place?.timeZoneIdentifier ?? TimeZone.current.identifier,
            source: .gps
        )
    }

    private func refreshStatus(_ authorization: CLAuthorizationStatus) {
        switch authorization {
        case .authorizedAlways, .authorizedWhenInUse:
            status = manager.accuracyAuthorization == .reducedAccuracy ? .reducedAccuracy : .allowed
        case .denied, .restricted:
            status = .denied
        default:
            status = .notDetermined
        }
    }
}
