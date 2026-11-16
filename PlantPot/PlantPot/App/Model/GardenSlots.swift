import Foundation

/// Places in the illustrated garden where a newly added plant can grow.
///
/// Potted plants (money plant and peace lily kept indoors, by a window or on a balcony) sit
/// beside the cottage. Everything else is planted in the four raised beds.
enum GardenSlots {
    /// Single bed beside the clinic shed in the illustrated garden.
    static let clinic = ScenePoint(xUnits: 21, yUnits: 134.9)

    /// Pots along the cottage path.
    static let potted: [ScenePoint] = [
        ScenePoint(xUnits: 32, yUnits: 61.5),
        ScenePoint(xUnits: 24.5, yUnits: 58),
        ScenePoint(xUnits: 42.5, yUnits: 59.5)
    ]

    /// Raised-bed positions, filled in an order that keeps the garden balanced.
    static let beds: [ScenePoint] = [
        ScenePoint(xUnits: 22, yUnits: 83),
        ScenePoint(xUnits: 70, yUnits: 83),
        ScenePoint(xUnits: 75, yUnits: 109),
        ScenePoint(xUnits: 24, yUnits: 109),
        ScenePoint(xUnits: 32, yUnits: 79.5),
        ScenePoint(xUnits: 79, yUnits: 80),
        ScenePoint(xUnits: 66, yUnits: 106),
        ScenePoint(xUnits: 33, yUnits: 105.5),
        ScenePoint(xUnits: 28, yUnits: 87.5),
        ScenePoint(xUnits: 76, yUnits: 87),
        ScenePoint(xUnits: 71, yUnits: 113),
        ScenePoint(xUnits: 28, yUnits: 113)
    ]

    static func prefersPot(kind: GardenPlantKind, placement: PlantPlacement) -> Bool {
        let hasPotArt = kind == .moneyPlant || kind == .peaceLily
        let sheltered = placement == .indoors || placement == .window || placement == .balcony
            || placement == .custom
        return hasPotArt && sheltered
    }

    /// The first free slot for a new plant, or nil when the garden is full.
    static func freeSlot(isPotted: Bool, taken: [ScenePoint]) -> ScenePoint? {
        let candidates = isPotted ? potted + beds : beds
        return candidates.first { slot in
            !taken.contains { abs($0.xUnits - slot.xUnits) < 1 && abs($0.yUnits - slot.yUnits) < 1 }
        }
    }

    /// Builds a garden plant for a catalogue entry in the next free slot.
    static func makePlant(
        from catalog: CatalogPlant,
        placement: PlantPlacement,
        spotName: String,
        existing: [GardenPlant]
    ) -> GardenPlant? {
        let wantsPot = prefersPot(kind: catalog.kind, placement: placement)
        let taken = existing.map(\.base)
        guard let slot = freeSlot(isPotted: wantsPot, taken: taken) else {
            return nil
        }
        let isPotted = potted.contains(slot)
        let scale = isPotted ? 0.85 : 1
        // Due today so Home shows a water task and the daily reminder has something to nudge.
        let dueToday = Calendar.current.date(byAdding: .day, value: -1, to: .now) ?? .now
        return GardenPlant(
            id: UUID().uuidString,
            name: catalog.name,
            kind: catalog.kind,
            health: .thriving,
            spot: spotName,
            base: slot,
            scale: scale,
            tagY: slot.yUnits - 12.5 * scale - 0.5,
            isPotted: isPotted,
            catalogID: catalog.id,
            waterEveryDays: 1,
            lastWatered: dueToday,
            isOutdoors: placement.isExposed
        )
    }
}
