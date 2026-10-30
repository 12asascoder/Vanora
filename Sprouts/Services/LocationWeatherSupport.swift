import Foundation
import os

extension LocationService {
    func loadWeatherForSavedPlace(force: Bool) async {
        guard let place, place.hasCoordinates else {
            return
        }
        await loadWeather(for: place, force: force)
    }

    func loadWeather(for place: PlaceSnapshot, force: Bool) async {
        weatherTask?.cancel()
        let shouldFetch = weatherMachine.beginFetch(
            now: Date(),
            latitude: place.latitude,
            longitude: place.longitude,
            force: force
        )
        weather = weatherMachine.snapshot
        persistWeatherCache()
        guard shouldFetch else {
            SproutLog.weather.info("using cached weather")
            return
        }
        weatherTask = Task {
            await self.runWeatherFetch(place: place)
        }
        await weatherTask?.value
    }

    func runWeatherFetch(place: PlaceSnapshot) async {
        let started = Date()
        let cap = Task { await self.capLoading() }
        do {
            let snapshot = try await weatherService.fetch(place: place)
            cap.cancel()
            acceptWeather(snapshot, place: place, started: started)
        } catch {
            cap.cancel()
            failWeather(error, place: place, started: started)
        }
    }

    func loadWeatherCache() {
        guard let data = UserDefaults.standard.data(forKey: SproutConfig.weatherCacheKey),
              let record = try? JSONDecoder().decode(WeatherCacheRecord.self, from: data) else {
            return
        }
        weatherMachine.cache = record
        weatherMachine.phase = .cached
        weather = record.weather
    }

    func persistWeatherCache() {
        guard let cache = weatherMachine.cache,
              let data = try? JSONEncoder().encode(cache) else {
            return
        }
        UserDefaults.standard.set(data, forKey: SproutConfig.weatherCacheKey)
    }

    private func capLoading() async {
        try? await Task.sleep(for: .seconds(SproutConfig.weatherTimeoutSeconds))
        if Task.isCancelled == false {
            weatherMachine.markTimedOutIfLoading()
        }
    }

    private func acceptWeather(_ snapshot: WeatherSnapshot, place: PlaceSnapshot, started: Date) {
        weatherMachine.finish(
            result: .success(snapshot),
            elapsed: Date().timeIntervalSince(started),
            latitude: place.latitude,
            longitude: place.longitude,
            now: Date()
        )
        weather = snapshot
        persistWeatherCache()
        SproutLog.weather.info("weather ready \(snapshot.condition, privacy: .public)")
        Task {
            await self.enrich(snapshot, place: place)
        }
    }

    private func failWeather(_ error: Error, place: PlaceSnapshot, started: Date) {
        if AppErrorMapper.isCancellation(error) {
            return
        }
        let mapped = AppErrorMapper.map(error, isOnline: NetworkMonitor.shared.isOnline) ?? .unknown
        SproutLog.weather.error("weather failed mapped=\(String(describing: mapped), privacy: .public)")
        weatherMachine.finish(
            result: .failure(mapped),
            elapsed: Date().timeIntervalSince(started),
            latitude: place.latitude,
            longitude: place.longitude,
            now: Date()
        )
        weather = weatherMachine.snapshot
        persistWeatherCache()
    }

    private func enrich(_ snapshot: WeatherSnapshot, place: PlaceSnapshot) async {
        let enriched = await weatherService.enrich(snapshot, place: place)
        guard self.place?.latitude == place.latitude, self.place?.longitude == place.longitude else {
            return
        }
        weather = enriched
        if var cache = weatherMachine.cache {
            cache.weather = enriched
            weatherMachine.cache = cache
            persistWeatherCache()
        }
    }
}

func countryCodeHint(for city: String) -> String {
    let indian: Set<String> = [
        "chennai", "mumbai", "delhi", "bengaluru", "bangalore", "hyderabad",
        "kolkata", "pune", "kochi", "coimbatore", "nandivaram guduvancheri",
        "guduvancheri"
    ]
    if indian.contains(city.lowercased()) {
        return "IN"
    }
    return ""
}
