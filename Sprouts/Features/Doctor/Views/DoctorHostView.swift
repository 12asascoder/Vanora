import SwiftUI

/// Hosts the existing Doctor stack inside Plant Pot’s tab shell.
/// Keeps Core ML / recovery / history on `AppStore`, synced from `AppModel` plants.
struct DoctorHostView: View {
    let app: AppModel
    @State private var store = AppStore(inMemory: true)
    @State private var router = AppRouter()

    var body: some View {
        DoctorStack(store: store, router: router)
            .onAppear { syncFromApp() }
            .onChange(of: app.plants.map(\.id)) { _, _ in
                syncFromApp()
            }
    }

    private func syncFromApp() {
        store.plants = app.plants.map(Self.carePlant(from:))
        store.profile.name = app.profile.name
        let city = app.profile.city ?? ""
        let region = app.profile.region ?? ""
        if city.isEmpty == false {
            store.profile.locationName = region.isEmpty ? city : "\(city), \(region)"
        }
    }

    private static func carePlant(from plant: GardenPlant) -> CareGardenPlant {
        let status: PlantHealthStatus = plant.health == .thriving ? .healthy : .attention
        let uuid = UUID(uuidString: plant.id) ?? uuidFromStableString(plant.id)
        return CareGardenPlant(
            id: uuid,
            name: plant.name,
            scientificName: plant.kind.rawValue,
            imageName: plant.artName,
            room: plant.spot,
            status: status,
            tags: [plant.health.title],
            suitability: 80,
            care: CareGuide(
                watering: "Every \(plant.waterEveryDays) days",
                wateringDetail: "Keep the soil lightly moist.",
                light: plant.isOutdoors ? "Outdoor light" : "Bright indoor light",
                lightDetail: plant.isOutdoors ? "Outdoor spot" : "Near a window",
                humidity: "Average",
                humidityDetail: "Room humidity is fine.",
                cleaning: "Dust leaves weekly",
                cleaningDetail: "Wipe gently with a damp cloth.",
                nextDrink: "Soon",
                idealTemp: "18–28°C"
            ),
            isSelected: false,
            isWishlisted: false,
            lastWatered: plant.lastWatered,
            lastWateredKnown: true,
            needsMist: false,
            photoData: nil
        )
    }

    private static func uuidFromStableString(_ value: String) -> UUID {
        var hasher = Hasher()
        hasher.combine(value)
        let hash = UInt64(bitPattern: Int64(hasher.finalize()))
        let bytes = withUnsafeBytes(of: hash) { Data($0) }
        var uuidBytes = [UInt8](repeating: 0, count: 16)
        for index in 0..<min(8, bytes.count) {
            uuidBytes[index] = bytes[index]
            uuidBytes[index + 8] = bytes[index]
        }
        return NSUUID(uuidBytes: uuidBytes) as UUID
    }
}
