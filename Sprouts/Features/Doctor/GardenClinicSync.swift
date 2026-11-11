import Foundation

/// Maps Doctor care-plant ids onto My Garden plants and keeps clinic state shared.
enum GardenClinicSync {
    static func gardenID(for careID: UUID?, plantName: String, in app: AppModel) -> String? {
        if let careID {
            if let byUUID = app.plants.first(where: { UUID(uuidString: $0.id) == careID }) {
                return byUUID.id
            }
            if let byStable = app.plants.first(where: { careUUID(for: $0.id) == careID }) {
                return byStable.id
            }
        }
        return app.matchPlant(named: plantName)?.id
    }

    static func careUUID(for gardenID: String) -> UUID {
        UUID(uuidString: gardenID) ?? uuidFromStableString(gardenID)
    }

    static func beginRecovery(
        app: AppModel,
        carePlantID: UUID?,
        plantName: String,
        day: Int
    ) -> String? {
        let linked = gardenID(for: carePlantID, plantName: plantName, in: app)
            ?? app.addDiagnosedPlant(named: plantName)?.id
        guard let linked else {
            return nil
        }
        app.beginClinic(plantID: linked, day: day)
        return linked
    }

    static func syncTrack(_ track: RecoveryTrack, to app: AppModel) {
        guard let linked = track.linkedPlantID
            ?? gardenID(for: nil, plantName: track.plantName, in: app) else {
            return
        }
        if track.statusLabel == "Protocol complete" || track.level == .strong {
            app.completeClinic(plantID: linked, plantName: track.plantName)
            return
        }
        app.updateClinicDay(plantID: linked, day: track.day)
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
