import SwiftUI

/// A raised wooden bed. `center` is the centre of the top diamond, in scene units.
struct GardenBed: Identifiable {
    let id: String
    let center: CGPoint
    let width: CGFloat
    let boxHeight: CGFloat

    var topHeight: CGFloat { width / 2 }

    /// Maps bed coordinates (a: toward right-front, b: toward left-front, each −1…1) to scene units.
    func point(a: CGFloat, b: CGFloat) -> CGPoint {
        let k: CGFloat = 0.62
        return CGPoint(x: center.x + (a - b) * width / 2 * k,
                       y: center.y + (a + b) * topHeight / 2 * k)
    }
}

/// All scene geometry lives here in "scene units": the scene is 100 wide × 150 tall and
/// is scaled uniformly to fit any screen (u = points per unit).
enum GardenLayout {
    static let sceneWidth: CGFloat = 100
    static let sceneHeight: CGFloat = 150
    static let aspect: CGFloat = sceneWidth / sceneHeight

    static let cottageRect = CGRect(x: 2, y: 5, width: 58, height: 52)

    static let beds: [GardenBed] = [
        GardenBed(id: "leafy",    center: CGPoint(x: 27, y: 82),  width: 34, boxHeight: 5),
        GardenBed(id: "kitchen",  center: CGPoint(x: 73, y: 82),  width: 34, boxHeight: 5),
        GardenBed(id: "recovery", center: CGPoint(x: 27, y: 108), width: 34, boxHeight: 5),
        GardenBed(id: "nursery",  center: CGPoint(x: 73, y: 108), width: 34, boxHeight: 5)
    ]

    /// Base plant size in scene units (at scale 1).
    static let plantSize: CGFloat = 13

    // MARK: Plants

    private static func p(_ id: String, _ name: String, _ kind: PlantKind, _ status: PlantStatus,
                          bed: Int, a: CGFloat, b: CGFloat, scale: CGFloat = 1, phase: Double,
                          loops: Bool = false) -> SceneGardenPlant {
        SceneGardenPlant(id: id, name: name, kind: kind, status: status,
                    position: beds[bed].point(a: a, b: b), scale: scale, phase: phase,
                    bedID: beds[bed].id, loopsGrowth: loops)
    }

    static let plants: [SceneGardenPlant] = [
        // Leafy bed – thriving
        p("l1", "Peace Lily",  .peaceLily,  .healthy,    bed: 0, a: -0.55, b: -0.5,  phase: 0.0),
        p("l2", "Fern",        .fern,       .healthy,    bed: 0, a: 0.5,   b: -0.6,  phase: 0.7),
        p("l3", "Snake Plant", .snakePlant, .healthy,    bed: 0, a: 0.0,   b: 0.0,   phase: 1.3),
        p("l4", "Money Plant", .moneyPlant, .healthy,    bed: 0, a: -0.6,  b: 0.5,   phase: 0.4),
        p("l5", "Tulsi",       .tulsi,      .healthy,    bed: 0, a: 0.55,  b: 0.5,   phase: 1.8),

        // Kitchen bed – tomatoes & herbs
        p("k1", "Tomato Plant", .tomato,    .healthy,    bed: 1, a: -0.5,  b: -0.5, scale: 1.15, phase: 0.2),
        p("k2", "Tomato Plant", .tomato,    .healthy,    bed: 1, a: 0.4,   b: -0.6, scale: 1.05, phase: 1.1),
        p("k3", "Tulsi",        .tulsi,     .recovering, bed: 1, a: 0.0,   b: 0.1,  phase: 0.9),
        p("k4", "Aloe Vera",    .aloeVera,  .healthy,    bed: 1, a: -0.6,  b: 0.5,  phase: 1.6),
        p("k5", "Tomato Plant", .tomato,    .affected,   bed: 1, a: 0.55,  b: 0.5,  phase: 0.5),

        // Recovery bed – affected and recovering
        p("r1", "Peace Lily",  .peaceLily,  .affected,   bed: 2, a: -0.5,  b: -0.55, phase: 0.3),
        p("r2", "Fern",        .fern,       .affected,   bed: 2, a: 0.5,   b: -0.55, phase: 1.0),
        p("r3", "Snake Plant", .snakePlant, .affected,   bed: 2, a: 0.0,   b: 0.0,   phase: 1.7),
        p("r4", "Money Plant", .moneyPlant, .recovering, bed: 2, a: -0.55, b: 0.5,   phase: 0.6),
        p("r5", "Aloe Vera",   .aloeVera,   .recovering, bed: 2, a: 0.55,  b: 0.5,   phase: 1.4),

        // Nursery bed – growth demo + mixed
        p("n1", "Snake Plant",  .snakePlant, .recovering, bed: 3, a: -0.55, b: -0.45, phase: 0.8),
        p("n2", "Tomato Plant", .tomato,     .recovering, bed: 3, a: 0.5,   b: -0.5,  phase: 1.5),
        p("n3", "Tulsi Seedling", .tulsi,    .healthy,    bed: 3, a: 0.0,   b: 0.0, scale: 1.1, phase: 0.1, loops: false),
        p("n4", "Fern",         .fern,       .healthy,    bed: 3, a: -0.5,  b: 0.5,   phase: 1.9),
        p("n5", "Aloe Vera",    .aloeVera,   .healthy,    bed: 3, a: 0.55,  b: 0.5,   phase: 0.35),

        // Potted by the front door
        SceneGardenPlant(id: "d1", name: "Money Plant", kind: .moneyPlant, status: .healthy,
                    position: CGPoint(x: 24.5, y: 57), scale: 0.9, phase: 0.6, potted: true),
        SceneGardenPlant(id: "d2", name: "Aloe Vera", kind: .aloeVera, status: .healthy,
                    position: CGPoint(x: 43.5, y: 58.5), scale: 0.85, phase: 1.2, potted: true)
    ]

    static func plants(inBed id: String) -> [SceneGardenPlant] {
        plants.filter { $0.bedID == id }.sorted { $0.position.y < $1.position.y }
    }

    static var pottedPlants: [SceneGardenPlant] {
        plants.filter { $0.potted }.sorted { $0.position.y < $1.position.y }
    }

    static func plant(withID id: String?) -> SceneGardenPlant? {
        guard let id else { return nil }
        return plants.first { $0.id == id }
    }

    // MARK: Path control points (scene units)

    static let mainPath: [CGPoint] = [
        CGPoint(x: 34, y: 52), CGPoint(x: 38, y: 60), CGPoint(x: 46, y: 65),
        CGPoint(x: 50, y: 73), CGPoint(x: 50, y: 88), CGPoint(x: 50, y: 101),
        CGPoint(x: 51, y: 114), CGPoint(x: 54, y: 123)
    ]
    static let stationPath: [CGPoint] = [
        CGPoint(x: 54, y: 123), CGPoint(x: 60, y: 129), CGPoint(x: 68, y: 133)
    ]
    static let pondPath: [CGPoint] = [
        CGPoint(x: 51, y: 116), CGPoint(x: 43, y: 125), CGPoint(x: 35, y: 132)
    ]
}
