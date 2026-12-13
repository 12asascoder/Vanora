import SwiftUI

/// A flower along the paths and fence: stem foot in scene units, and petal colour.
struct GardenFlowerSpec: Sendable {
    let xUnits: CGFloat
    let footY: CGFloat
    let petal: UInt32
}

/// Every flower in the garden, each nodding in the breeze on its own rhythm.
struct GardenFlowersView: View {
    let viewport: GardenViewport
    let time: Double
    var flowers: [GardenFlowerSpec] = GardenFlowersView.classicFlowers

    /// Flower height in scene units.
    private static let height: CGFloat = 6.2
    private static let stemColor = Color(gardenHex: 0x5B8C45)
    private static let leafColor = Color(gardenHex: 0x6FA34A)

    /// The flowers of the original illustration.
    static let classicFlowers = [
        GardenFlowerSpec(xUnits: 14, footY: 66, petal: 0xF4B996),
        GardenFlowerSpec(xUnits: 18.5, footY: 69, petal: 0xFBF3E0),
        GardenFlowerSpec(xUnits: 23, footY: 66.5, petal: 0xE88B8B),
        GardenFlowerSpec(xUnits: 29, footY: 69, petal: 0xF2D16B),
        GardenFlowerSpec(xUnits: 33, footY: 65.5, petal: 0xF4B996),
        GardenFlowerSpec(xUnits: 60, footY: 68, petal: 0xE88B8B),
        GardenFlowerSpec(xUnits: 66, footY: 70.5, petal: 0xFBF3E0),
        GardenFlowerSpec(xUnits: 72, footY: 67, petal: 0xF2D16B),
        GardenFlowerSpec(xUnits: 79, footY: 70, petal: 0xF4B996),
        GardenFlowerSpec(xUnits: 86, footY: 67.5, petal: 0xC9A7E0),
        GardenFlowerSpec(xUnits: 92, footY: 70, petal: 0xFBF3E0),
        GardenFlowerSpec(xUnits: 45.5, footY: 96.5, petal: 0xF2D16B),
        GardenFlowerSpec(xUnits: 55, footY: 96.5, petal: 0xE88B8B),
        GardenFlowerSpec(xUnits: 46, footY: 140, petal: 0xFBF3E0),
        GardenFlowerSpec(xUnits: 51, footY: 143, petal: 0xF4B996),
        GardenFlowerSpec(xUnits: 56, footY: 141, petal: 0xC9A7E0),
        GardenFlowerSpec(xUnits: 7, footY: 106, petal: 0xF2D16B),
        GardenFlowerSpec(xUnits: 96, footY: 108, petal: 0xE88B8B)
    ]

    /// Flowers in the strip where the clinic stall, compost corner and props now stand.
    private static func isUnderStations(_ flower: GardenFlowerSpec) -> Bool {
        flower.xUnits >= 50 && flower.footY < 75
    }

    /// Replacements for those flowers, on open grass below the props.
    private static let besideStations = [
        GardenFlowerSpec(xUnits: 89, footY: 74.5, petal: 0xC9A7E0),
        GardenFlowerSpec(xUnits: 96, footY: 75.5, petal: 0xFBF3E0)
    ]

    /// The flowers for an arrangement. In the expandable garden, flowers below the beds move down
    /// with the bottom fence, and the ones where the stations now stand move beside them.
    static func flowers(for arrangement: GardenArrangement, extraRows: Int) -> [GardenFlowerSpec] {
        guard arrangement == .expandable else {
            return classicFlowers
        }
        let shift = CGFloat(GardenExpansion.shift(extraRows: extraRows))
        let cut = CGFloat(GardenExpansion.cutY)
        let moved = classicFlowers
            .filter { !isUnderStations($0) }
            .map { flower in
                flower.footY > cut
                    ? GardenFlowerSpec(xUnits: flower.xUnits, footY: flower.footY + shift, petal: flower.petal)
                    : flower
            }
        return moved + besideStations
    }

    var body: some View {
        Canvas { context, _ in
            context.scaleBy(x: viewport.unit, y: viewport.unit)
            for (index, flower) in flowers.enumerated() {
                let rhythm = Double(index % 5)
                let lean = 4.5 * GardenMotion.swing(time, period: 2.6 + rhythm * 0.35, offset: Double(index) * 0.7)
                let nod = 6 * GardenMotion.swing(time, period: 1.9 + rhythm * 0.25, offset: Double(index) * 0.4)
                var stem = context
                stem.translateBy(x: flower.xUnits, y: flower.footY)
                stem.rotate(by: .degrees(lean))
                drawFlower(flower, in: stem, nod: nod)
            }
        }
        .frame(width: viewport.worldSize.width, height: viewport.worldSize.height)
        .allowsHitTesting(false)
    }

    /// Draws one flower with its foot at the context origin.
    private func drawFlower(_ flower: GardenFlowerSpec, in context: GraphicsContext, nod: Double) {
        let height = Self.height
        let stemWidth = max(0.2, height * 0.06)
        let stem = CGRect(x: -stemWidth / 2, y: -height * 0.75, width: stemWidth, height: height * 0.75)
        context.fill(Path(roundedRect: stem, cornerRadius: stemWidth / 2), with: .color(Self.stemColor))

        var leaf = context
        leaf.translateBy(x: height * 0.12, y: -height * 0.24)
        leaf.rotate(by: .degrees(-28))
        let leafRect = CGRect(x: -height * 0.13, y: -height * 0.06, width: height * 0.26, height: height * 0.12)
        leaf.fill(Path(ellipseIn: leafRect), with: .color(Self.leafColor))

        let head = height * 0.34
        var bloom = context
        bloom.translateBy(x: 0, y: -head / 2 - height * 0.62)
        bloom.rotate(by: .degrees(nod))
        let petalColor = Color(gardenHex: flower.petal)
        for petal in 0..<5 {
            var leafPetal = bloom
            leafPetal.rotate(by: .degrees(Double(petal) * 72))
            let rect = CGRect(x: -head * 0.25, y: -head * 0.3 - head * 0.31, width: head * 0.5, height: head * 0.62)
            leafPetal.fill(Path(ellipseIn: rect), with: .color(petalColor))
        }
        bloom.fill(GardenShapes.disc(.zero, diameter: head * 0.36), with: .color(GardenPalette.sunlight))
    }
}

// MARK: - Previews
#Preview("Garden flowers") {
    GeometryReader { proxy in
        let viewport = GardenViewport(size: proxy.size)
        ZStack {
            GardenPalette.canvas
            GardenFlowersView(viewport: viewport, time: 1.5)
        }
    }
    .frame(width: 390, height: 780)
}
