import SwiftUI

/// Hosts the existing Doctor stack inside Plant Pot’s tab shell.
/// Keeps Core ML / recovery / history on `AppStore`, synced from `AppModel` plants.
struct DoctorHostView: View {
    let app: AppModel
    @Bindable var router: AppRouter
    @State private var store = AppStore(inMemory: true)

    var body: some View {
        DoctorStack(app: app, store: store, router: router)
            .onAppear { syncFromApp() }
            .onChange(of: plantSyncSignature) { _, _ in
                syncFromApp()
            }
    }

    private var plantSyncSignature: [String] {
        app.plants.map {
            "\($0.id)|\($0.name)|\($0.health.rawValue)|\($0.clinicDay ?? -1)|\($0.spot)"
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
        return CareGardenPlant(
            id: GardenClinicSync.careUUID(for: plant.id),
            name: plant.name,
            scientificName: "",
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
}

// MARK: - Previews
#Preview("Doctor host") {
    DoctorHostView(app: .previewWithPlants(), router: AppRouter())
}
