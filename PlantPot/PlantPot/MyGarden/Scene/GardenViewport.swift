import Foundation
import SwiftUI

// MARK: - Viewport

/// Maps garden scene units (100 × 150, taller when beds are added) onto the screen,
/// like a camera over the garden.
struct GardenViewport: Equatable {
    static let sceneWidth: CGFloat = 100
    /// Height of the original illustration.
    static let sceneHeight: CGFloat = 150
    /// My Garden keeps this scene point at the centre of the screen.
    static let gardenFocus = ScenePoint(xUnits: 50, yUnits: 78.8)

    let size: CGSize
    /// Scene point kept at the centre of the view.
    let focus: ScenePoint
    /// Points per scene unit when the view is 390 pt wide.
    let referenceUnit: CGFloat
    /// How much the drawn scene is enlarged on screen. Scenes are drawn at a capped size and
    /// zoomed with a transform, so camera moves never redraw the artwork.
    var magnification: CGFloat = 1
    /// Pairs of raised beds added below the original four. Each pair makes the scene 26 units taller.
    let extraRows: Int
    /// Fixed top-left corner of the scene, used when the garden scrolls. Overrides `focus`.
    var pinnedOrigin: CGPoint?

    init(
        size: CGSize,
        focus: ScenePoint = GardenViewport.gardenFocus,
        referenceUnit: CGFloat = 4.5,
        extraRows: Int = 0
    ) {
        self.size = size
        self.focus = focus
        self.referenceUnit = referenceUnit
        self.extraRows = max(extraRows, 0)
    }

    /// Scene height in units, including any added rows of beds.
    var sceneHeight: CGFloat {
        CGFloat(GardenExpansion.sceneHeight(extraRows: extraRows))
    }

    /// Points per scene unit for this view.
    var unit: CGFloat {
        max(size.width, 320) * referenceUnit / 390
    }

    var worldSize: CGSize {
        CGSize(width: Self.sceneWidth * unit, height: sceneHeight * unit)
    }

    /// Size of the original 100 × 150 illustration. Full-scene art layers are drawn at this size.
    var baseWorldSize: CGSize {
        CGSize(width: Self.sceneWidth * unit, height: Self.sceneHeight * unit)
    }

    /// Top-left corner of the scene, in screen points.
    ///
    /// Origin is clamped so the illustration always covers the viewport whenever the
    /// drawn world is large enough — otherwise an off-centre focus (e.g. location step)
    /// leaves a strip of empty canvas on the opposite edge.
    var worldOrigin: CGPoint {
        if let pinnedOrigin {
            return pinnedOrigin
        }
        let raw = CGPoint(
            x: size.width / 2 - CGFloat(focus.xUnits) * unit,
            y: size.height / 2 - CGFloat(focus.yUnits) * unit
        )
        return CGPoint(
            x: clampedOrigin(raw: raw.x, view: size.width, world: worldSize.width),
            y: clampedOrigin(raw: raw.y, view: size.height, world: worldSize.height)
        )
    }

    /// Keeps the scene covering the view when possible; centres it when the world is smaller.
    private func clampedOrigin(raw: CGFloat, view: CGFloat, world: CGFloat) -> CGFloat {
        guard view > 0, world > 0 else {
            return raw
        }
        if world >= view {
            return min(0, max(view - world, raw))
        }
        return (view - world) / 2
    }

    /// A scene point inside the scene's own frame.
    func worldPoint(_ point: ScenePoint) -> CGPoint {
        CGPoint(x: CGFloat(point.xUnits) * unit, y: CGFloat(point.yUnits) * unit)
    }

    /// A scene point on screen.
    func screenPoint(_ point: ScenePoint) -> CGPoint {
        let local = worldPoint(point)
        return CGPoint(x: local.x + worldOrigin.x, y: local.y + worldOrigin.y)
    }

    func length(_ units: Double) -> CGFloat {
        CGFloat(units) * unit
    }

    /// Largest reference unit the artwork is drawn at. Closer views are a zoom of this drawing,
    /// which keeps memory low and camera moves smooth.
    static let maxDrawingUnit: CGFloat = 6

    /// The viewport the scene is actually drawn in: the same view, capped at `maxDrawingUnit`.
    var drawing: GardenViewport {
        let capped = min(referenceUnit, Self.maxDrawingUnit)
        var drawn = GardenViewport(size: size, focus: focus, referenceUnit: capped, extraRows: extraRows)
        drawn.magnification = referenceUnit / capped
        drawn.pinnedOrigin = pinnedOrigin
        return drawn
    }
}

// MARK: - Motion helpers

/// Small, deterministic loop functions. Every animation in the scene is a function of time,
/// so the whole garden pauses cleanly when Reduce Motion is on.
enum GardenMotion {
    /// Position within a repeating cycle, from 0 up to (not including) 1.
    static func cycle(_ time: Double, period: Double, offset: Double = 0) -> Double {
        let value = (time + offset) / period
        return value - value.rounded(.down)
    }

    /// Smooth back-and-forth between -1 and 1. `period` is one direction, like a CSS alternate loop.
    static func swing(_ time: Double, period: Double, offset: Double = 0) -> Double {
        sin(cycle(time, period: period * 2, offset: offset) * 2 * .pi)
    }

    /// Smooth back-and-forth between 0 and 1.
    static func breathe(_ time: Double, period: Double, offset: Double = 0) -> Double {
        (swing(time, period: period, offset: offset) + 1) / 2
    }

    /// Rises from 0 to 1 and back to 0 over one cycle.
    static func pulse(_ progress: Double) -> Double {
        0.5 - 0.5 * cos(progress * 2 * .pi)
    }

    static func easeOut(_ progress: Double) -> Double {
        1 - (1 - progress) * (1 - progress)
    }
}
