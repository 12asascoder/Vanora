import SwiftUI

/// Four raised wooden beds. Each row (back, front) is drawn bed-first then plants, so front-row
/// beds correctly overlap back-row plants.
struct GardenBedsView: View {
    let unit: CGFloat
    /// When true and the store is empty, fall back to layout demo plants (decorative washes).
    var useDemoWhenEmpty: Bool = false
    @EnvironmentObject private var store: GardenStore

    var body: some View {
        ZStack {
            row([0, 1])
            row([2, 3])
        }
    }

    private func plantsInBed(_ id: String) -> [SceneGardenPlant] {
        let live = store.plants(inBed: id)
        if live.isEmpty == false { return live }
        if useDemoWhenEmpty && store.isEmpty {
            return GardenLayout.plants(inBed: id)
        }
        return []
    }

    private func row(_ indices: [Int]) -> some View {
        ZStack {
            SceneCanvas { c in
                for i in indices { GardenBedsView.drawBed(&c, GardenLayout.beds[i], index: i) }
            }
            .accessibilityHidden(true)

            ForEach(indices, id: \.self) { i in
                ForEach(plantsInBed(GardenLayout.beds[i].id)) { plant in
                    let live = store.plant(plant.id) != nil
                    PlantMarkerView(
                        plantID: live ? plant.id : nil,
                        plantSnapshot: live ? nil : plant,
                        unit: unit,
                        isInteractive: live
                    )
                }
            }
        }
    }

    // MARK: Bed artwork

    static func drawBed(_ c: inout GraphicsContext, _ bed: GardenBed, index: Int) {
        let box = IsoFaces(center: bed.center, width: bed.width, boxHeight: bed.boxHeight)
        var rng = SeededRandom(UInt64(900 + index))

        // cast shadow
        c.softShadow(Path.polygon([
            CGPoint(x: box.left[3].x + 1, y: box.left[3].y + bed.boxHeight),
            CGPoint(x: box.right[2].x, y: box.right[2].y + 1.5),
            CGPoint(x: box.right[1].x + 3, y: box.right[1].y + bed.boxHeight + 1.5),
            CGPoint(x: box.right[1].x, y: box.right[1].y)
        ]), blur: 1.4, opacity: 0.2)

        // plank walls
        c.fillPoly(box.left, top: Palette.woodLight, bottom: Palette.woodMid)
        c.fillPoly(box.right, top: Palette.woodMid, bottom: Palette.woodDark.lighter(0.1))
        let planks = 3
        for f in [box.left, box.right] {
            for k in 1..<planks {
                let t = CGFloat(k) / CGFloat(planks)
                c.strokeLine(lerp(f[0], f[3], t), lerp(f[1], f[2], t), Palette.woodDark.opacity(0.35), width: 0.3)
            }
            // wood grain flecks
            for _ in 0..<14 {
                let u = rng.cg(0.05, 0.95), v = rng.cg(0.1, 0.9)
                let p = lerp(lerp(f[0], f[1], u), lerp(f[3], f[2], u), v)
                c.fillEllipse(p, rx: rng.cg(0.6, 1.8), ry: 0.12, Palette.woodDark.opacity(0.22))
            }
        }
        // corner posts
        c.strokeLine(box.left[1], box.left[2], Palette.woodDark.opacity(0.55), width: 0.8)
        c.strokeLine(box.left[0], box.left[3], Palette.woodLight.lighter(0.1), width: 0.8)
        c.strokeLine(box.right[1], box.right[2], Palette.woodDark.opacity(0.6), width: 0.8)

        // soil bed with lighter, hand-painted dabs
        c.fillPoly(box.top, Palette.woodLight.lighter(0.12))                           // top rim
        c.fillPoly(box.insetTop(0.9), top: Palette.soil.lighter(0.08), bottom: Palette.soilDark)
        for _ in 0..<40 {
            let a = rng.cg(-0.8, 0.8), b = rng.cg(-0.8, 0.8)
            let p = bed.point(a: a, b: b)
            c.fillEllipse(p, rx: rng.cg(0.4, 1.0), ry: rng.cg(0.2, 0.4),
                          rng.pick([Palette.soil.lighter(0.18), Palette.soilDark, Palette.soil]).opacity(0.7))
        }
        // rim highlight along the lit back edges
        c.strokeLine(box.top[3], box.top[0], Color.white.opacity(0.3), width: 0.5)
        c.strokeLine(box.top[0], box.top[1], Color.white.opacity(0.18), width: 0.5)
    }
}
