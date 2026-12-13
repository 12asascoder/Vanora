import Foundation

/// Places in the illustrated garden where a newly added plant can grow.
///
/// Potted plants (money plant and peace lily kept indoors, by a window or on a balcony) sit
/// beside the cottage. Everything else is planted in the raised beds. The garden starts with
/// four beds (12 places); when they are full, two more beds are added below, and so on, so
/// there is always room for another plant.
enum GardenSlots {
    /// The patient's place inside the clinic stall beside the cottage.
    static let clinic = GardenStations.besideHouse.clinic.point(legacyClinic)
    /// A clinic patient is drawn smaller so it fits the stall.
    static let clinicScale = 0.45

    /// Tag height for a plant in the clinic.
    static var clinicTagY: Double {
        clinic.yUnits - 12.5 * clinicScale - 0.5
    }

    /// Where the clinic patient stood when the clinic was at the bottom of the garden.
    static let legacyClinic = ScenePoint(xUnits: 21, yUnits: 134.9)

    /// Pots along the cottage path.
    static let potted: [ScenePoint] = [
        ScenePoint(xUnits: 32, yUnits: 61.5),
        ScenePoint(xUnits: 24.5, yUnits: 58),
        ScenePoint(xUnits: 42.5, yUnits: 59.5)
    ]

    /// The four original raised beds, filled in an order that keeps the garden balanced.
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

    /// Places in an added pair of beds before it is moved down: the same spots as the lower
    /// original pair, filled left, right, left, right so both new beds grow together.
    private static let addedRowTemplate: [ScenePoint] = [
        ScenePoint(xUnits: 24, yUnits: 109),
        ScenePoint(xUnits: 75, yUnits: 109),
        ScenePoint(xUnits: 33, yUnits: 105.5),
        ScenePoint(xUnits: 66, yUnits: 106),
        ScenePoint(xUnits: 28, yUnits: 113),
        ScenePoint(xUnits: 71, yUnits: 113)
    ]

    /// Top of the lower original pair of beds. Each added pair sits one row spacing further down.
    private static let lowerRowTop = 95.5

    /// The six places in added pair `row` (1 is the first pair below the original four beds).
    static func addedRowSlots(_ row: Int) -> [ScenePoint] {
        let shift = GardenExpansion.shift(extraRows: row)
        return addedRowTemplate.map { ScenePoint(xUnits: $0.xUnits, yUnits: $0.yUnits + shift) }
    }

    /// Which added pair of beds a point is in; 0 for the original four beds and the cottage.
    static func addedRow(of point: ScenePoint) -> Int {
        guard point.yUnits >= GardenExpansion.cutY else {
            return 0
        }
        return max(Int(((point.yUnits - lowerRowTop) / GardenExpansion.rowSpacing).rounded(.down)), 0)
    }

    /// The bed place a plant owns. A clinic patient keeps its home place so nothing else takes it.
    static func occupiedSlot(of plant: GardenPlant) -> ScenePoint? {
        plant.isInClinic ? plant.homeBase : plant.base
    }

    /// Pairs of beds to add for these plants. Only outdoor plants are drawn in the beds,
    /// so indoor plants never make the garden grow.
    static func extraRows(for plants: [GardenPlant]) -> Int {
        plants
            .filter(\.isOutdoors)
            .compactMap(occupiedSlot(of:))
            .map(addedRow(of:))
            .max() ?? 0
    }

    static func prefersPot(kind: GardenPlantKind, placement: PlantPlacement) -> Bool {
        let hasPotArt = kind == .moneyPlant || kind == .peaceLily
        let sheltered = placement == .indoors || placement == .window || placement == .balcony
            || placement == .custom
        return hasPotArt && sheltered
    }

    /// The first free place for a new plant: a pot (if it wants one), then the original beds,
    /// then the added beds. When every bed is taken, the first place of the next pair is returned,
    /// which is what makes the garden grow.
    static func freeSlot(isPotted: Bool, taken: [ScenePoint]) -> ScenePoint {
        func isFree(_ slot: ScenePoint) -> Bool {
            !taken.contains { abs($0.xUnits - slot.xUnits) < 1 && abs($0.yUnits - slot.yUnits) < 1 }
        }
        if let slot = ((isPotted ? potted : []) + beds).first(where: isFree) {
            return slot
        }
        var row = 1
        while true {
            if let slot = addedRowSlots(row).first(where: isFree) {
                return slot
            }
            row += 1
        }
    }

    /// Places already in use for a new plant. Outdoor plants only compete with outdoor plants;
    /// indoor plants keep unique places among every plant, as before.
    static func takenSlots(forOutdoorPlant isOutdoors: Bool, existing: [GardenPlant]) -> [ScenePoint] {
        let competing = isOutdoors ? existing.filter(\.isOutdoors) : existing
        return competing.compactMap(occupiedSlot(of:))
    }

    /// Builds a garden plant for a catalogue entry in the next free place. Never fails:
    /// a full garden gets a new pair of beds.
    static func makePlant(
        from catalog: CatalogPlant,
        placement: PlantPlacement,
        spotName: String,
        existing: [GardenPlant]
    ) -> GardenPlant {
        let wantsPot = prefersPot(kind: catalog.kind, placement: placement)
        let taken = takenSlots(forOutdoorPlant: placement.isExposed, existing: existing)
        let slot = freeSlot(isPotted: wantsPot, taken: taken)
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
