import SwiftUI

// MARK: - Arrangement

/// How the garden artwork is laid out.
enum GardenArrangement: Equatable, Sendable {
    /// The original illustration, with the clinic and compost corner by the bottom fence.
    /// Used by close-up scenes (fertiliser screens, feature tour) that are framed on that corner.
    case classic
    /// The clinic and compost corner stand beside the cottage, and raised beds are added
    /// below the original four in pairs as the garden fills up.
    case expandable
}

// MARK: - Placement

/// Moves and scales a piece of the original artwork to a new spot. Scene units.
struct GardenPlacement: Equatable, Sendable {
    /// Top-left corner of the piece in the original illustration.
    let source: CGPoint
    /// Top-left corner of the piece where it is drawn now.
    let target: CGPoint
    let scale: CGFloat

    static let identity = GardenPlacement(source: .zero, target: .zero, scale: 1)

    /// Where a point of the original artwork ends up.
    func point(_ point: ScenePoint) -> ScenePoint {
        ScenePoint(
            xUnits: Double(target.x) + (point.xUnits - Double(source.x)) * Double(scale),
            yUnits: Double(target.y) + (point.yUnits - Double(source.y)) * Double(scale)
        )
    }

    /// Lets drawing code written for the original artwork draw at the new spot.
    func apply(to context: inout GraphicsContext) {
        context.translateBy(x: target.x - source.x * scale, y: target.y - source.y * scale)
        context.scaleBy(x: scale, y: scale)
    }
}

/// Where the clinic stall, the compost corner and its gardening props stand.
struct GardenStations: Equatable, Sendable {
    let compost: GardenPlacement
    let clinic: GardenPlacement
    /// Watering can, basket, jars and banana peel that belong to the compost corner.
    let props: GardenPlacement

    static let classic = GardenStations(compost: .identity, clinic: .identity, props: .identity)

    /// The upper garden: clinic stall right beside the cottage, then the compost corner with its
    /// watering can, basket and jars in front of it, clear of the right-hand fence.
    /// All three are the original vector artwork, scaled down evenly (never stretched).
    static let besideHouse = GardenStations(
        compost: GardenPlacement(
            source: CGPoint(x: 53.2, y: 121.9),
            target: CGPoint(x: 72.5, y: 51.5),
            scale: 0.45
        ),
        clinic: GardenPlacement(
            source: CGPoint(x: 6.232, y: 120.1),
            target: CGPoint(x: 53, y: 53.5),
            scale: 0.6
        ),
        props: GardenPlacement(
            source: CGPoint(x: 54.3, y: 136.782),
            target: CGPoint(x: 75, y: 62.5),
            scale: 0.45
        )
    )

    /// Centre of the clinic stall, where the Doctor screens point their camera.
    static var clinicCenter: ScenePoint {
        besideHouse.clinic.point(ScenePoint(xUnits: 22.55, yUnits: 133.3))
    }

    static func of(_ arrangement: GardenArrangement) -> GardenStations {
        arrangement == .classic ? classic : besideHouse
    }

    /// Tip of the brewing tag, above the compost bin.
    static var brewTag: ScenePoint {
        besideHouse.compost.point(ScenePoint(xUnits: 76, yUnits: 124.5))
    }

    /// Centre of the tap target that opens the plant doctor.
    static var clinicHotspot: ScenePoint {
        besideHouse.clinic.point(ScenePoint(xUnits: 18, yUnits: 128))
    }

    /// Centre of the tap target that opens the fertiliser station.
    static var compostHotspot: ScenePoint {
        besideHouse.compost.point(ScenePoint(xUnits: 78, yUnits: 128))
    }
}

// MARK: - Layout

/// Measurements of the expandable garden, in scene units.
enum GardenExpansion {
    /// Height of the original illustration.
    static let baseHeight: Double = 150
    /// Distance between one pair of raised beds and the next.
    static let rowSpacing: Double = 26
    /// Everything in the artwork below this line moves down when beds are added.
    static let cutY: Double = 121.5
    /// The painted grass colour at the bottom of `garden-back`, used below the original artwork.
    static let grass = Color(gardenHex: 0x99BA6C)

    /// How far the bottom of the garden moves down for `extraRows` added pairs of beds.
    static func shift(extraRows: Int) -> Double {
        rowSpacing * Double(max(extraRows, 0))
    }

    static func sceneHeight(extraRows: Int) -> Double {
        baseHeight + shift(extraRows: extraRows)
    }
}

/// A cut-out of the original artwork and where it sits in the original illustration.
struct GardenPiece: Sendable {
    let asset: String
    let rect: CGRect

    static let groundUpper = GardenPiece(
        asset: "garden-ground-upper",
        rect: CGRect(x: -1, y: 0, width: 103, height: 129.5)
    )
    static let groundRow = GardenPiece(
        asset: "garden-ground-row",
        rect: CGRect(x: 28.323, y: 95.136, width: 81.96, height: 29.606)
    )
    static let groundLower = GardenPiece(
        asset: "garden-ground-lower",
        rect: CGRect(x: -8.561, y: 122.743, width: 112.531, height: 27.353)
    )
    static let pathUpper = GardenPiece(
        asset: "garden-path-upper",
        rect: CGRect(x: 0, y: 0, width: 100, height: 100)
    )
    static let pathTile = GardenPiece(
        asset: "garden-path-tile",
        rect: CGRect(x: 40, y: 88, width: 20, height: 12)
    )
    static let midUpper = GardenPiece(
        asset: "garden-mid-upper",
        rect: CGRect(x: -1, y: 0, width: 103, height: 129.5)
    )
    static let midRow = GardenPiece(
        asset: "garden-mid-row",
        rect: CGRect(x: -0.487, y: 98.632, width: 99.599, height: 23.468)
    )
    static let midLower = GardenPiece(
        asset: "garden-mid-lower",
        rect: CGRect(x: 33.158, y: 119.55, width: 25.954, height: 25.431)
    )
    static let clinicStall = GardenPiece(
        asset: "garden-clinic-stall",
        rect: CGRect(x: 6.232, y: 120.1, width: 32.636, height: 26.401)
    )
    static let compostStation = GardenPiece(
        asset: "garden-compost-station",
        rect: CGRect(x: 53.2, y: 121.9, width: 49.4, height: 27.2)
    )
    static let stationProps = GardenPiece(
        asset: "garden-station-props",
        rect: CGRect(x: 54.3, y: 136.782, width: 46.767, height: 12.068)
    )
    static let frontUpper = GardenPiece(
        asset: "garden-front-upper",
        rect: CGRect(x: -1, y: 0, width: 103, height: 122.5)
    )
    static let frontLower = GardenPiece(
        asset: "garden-front-lower",
        rect: CGRect(x: -1, y: 119.5, width: 103, height: 30.5)
    )
    static let fenceTile = GardenPiece(
        asset: "garden-fence-tile",
        rect: CGRect(x: -1, y: 115.25, width: 103, height: 6.25)
    )

    /// Path tiles repeat every 12 units from the end of `pathUpper`.
    static let pathTileStep: Double = 12
    /// Side-fence tiles repeat every 6.25 units, the post spacing of the original fence.
    static let fenceTileStep: Double = 6.25
}

// MARK: - Drawing

/// One cut-out drawn at its scene rect, moved down by `shift` or placed somewhere new.
struct GardenPieceView: View {
    let piece: GardenPiece
    let unit: CGFloat
    var shift: Double = 0
    var placement: GardenPlacement?

    var body: some View {
        let rect = drawnRect
        Image(piece.asset)
            .resizable()
            .frame(width: rect.width * unit, height: rect.height * unit)
            .offset(x: rect.minX * unit, y: rect.minY * unit)
            .allowsHitTesting(false)
    }

    private var drawnRect: CGRect {
        if let placement {
            return CGRect(
                x: placement.target.x,
                y: placement.target.y,
                width: piece.rect.width * placement.scale,
                height: piece.rect.height * placement.scale
            )
        }
        return piece.rect.offsetBy(dx: 0, dy: CGFloat(shift))
    }
}

/// Sky and grass behind everything. Below the original artwork the grass carries on in its painted colour.
struct GardenExpandableBack: View {
    let size: CGSize
    let baseSize: CGSize

    var body: some View {
        ZStack(alignment: .topLeading) {
            if size.height > baseSize.height {
                GardenExpansion.grass
                    .frame(width: size.width, height: size.height - baseSize.height + 1)
                    .offset(y: baseSize.height - 1)
            }
            GardenArtLayer(name: "garden-back", size: baseSize)
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .allowsHitTesting(false)
    }
}

/// Grass shading, path, raised beds, both stations and the gardening props: everything behind the plants.
struct GardenExpandableMid: View {
    let viewport: GardenViewport

    var body: some View {
        let unit = viewport.unit
        let rows = viewport.extraRows
        let shift = GardenExpansion.shift(extraRows: rows)
        let stations = GardenStations.besideHouse
        ZStack(alignment: .topLeading) {
            GardenPieceView(piece: .groundUpper, unit: unit)
            ForEach(0..<rows, id: \.self) { row in
                GardenPieceView(piece: .groundRow, unit: unit, shift: GardenExpansion.rowSpacing * Double(row + 1))
            }
            GardenPieceView(piece: .groundLower, unit: unit, shift: shift)

            GardenPieceView(piece: .pathUpper, unit: unit)
            ForEach(0..<pathTileCount, id: \.self) { tile in
                GardenPieceView(
                    piece: .pathTile,
                    unit: unit,
                    shift: GardenPiece.pathTileStep * Double(tile + 1)
                )
            }

            GardenPieceView(piece: .midUpper, unit: unit)
            ForEach(0..<rows, id: \.self) { row in
                GardenPieceView(piece: .midRow, unit: unit, shift: GardenExpansion.rowSpacing * Double(row + 1))
            }
            GardenPieceView(piece: .midLower, unit: unit, shift: shift)

            GardenPieceView(piece: .clinicStall, unit: unit, placement: stations.clinic)
            GardenPieceView(piece: .compostStation, unit: unit, placement: stations.compost)
            GardenPieceView(piece: .stationProps, unit: unit, placement: stations.props)
        }
        .frame(width: viewport.worldSize.width, height: viewport.worldSize.height, alignment: .topLeading)
        .clipped()
        .allowsHitTesting(false)
    }

    /// Enough 12-unit path tiles to run from the end of the upper path to the bottom of the scene.
    private var pathTileCount: Int {
        let pathEnd = Double(GardenPiece.pathUpper.rect.maxY)
        let remaining = GardenExpansion.sceneHeight(extraRows: viewport.extraRows) - pathEnd
        return max(Int((remaining / GardenPiece.pathTileStep).rounded(.up)), 0)
    }
}

/// Side fences, bushes and the bottom fence with its gate.
struct GardenExpandableFront: View {
    let viewport: GardenViewport

    var body: some View {
        let unit = viewport.unit
        let shift = GardenExpansion.shift(extraRows: viewport.extraRows)
        ZStack(alignment: .topLeading) {
            GardenPieceView(piece: .frontUpper, unit: unit)
            ForEach(0..<fenceTileCount, id: \.self) { tile in
                GardenPieceView(
                    piece: .fenceTile,
                    unit: unit,
                    shift: GardenPiece.fenceTileStep * Double(tile + 1)
                )
            }
            GardenPieceView(piece: .frontLower, unit: unit, shift: shift)
        }
        .frame(width: viewport.worldSize.width, height: viewport.worldSize.height, alignment: .topLeading)
        .clipped()
        .allowsHitTesting(false)
    }

    /// Side-fence tiles that bridge the gap opened by the added rows.
    private var fenceTileCount: Int {
        let gap = GardenExpansion.shift(extraRows: viewport.extraRows)
        return max(Int((gap / GardenPiece.fenceTileStep).rounded(.up)), 0)
    }
}
