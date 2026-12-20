import SwiftUI

// MARK: - Plant sprite

/// One of the user's plants growing in its garden slot.
///
/// Healthy plants sway gently, plants that need care droop slowly over a pulsing amber glow,
/// and recovering plants breathe a little. Each plant grows in when the garden first appears.
struct GardenPlantSprite: View {
    let plant: GardenPlant
    let viewport: GardenViewport
    let time: Double
    let order: Int
    let isSelected: Bool
    let hasAppeared: Bool
    var isNewlyAdded: Bool = false
    /// Draws the plant's species illustration when one exists (My Garden only).
    var usesSpeciesArt = false
    var onRippleFinished: () -> Void = {}
    let onTap: () -> Void

    /// The art's bottom-centre sits at this point of its frame.
    private static let footAnchor = UnitPoint(x: 0.5, y: 0.9286)

    var body: some View {
        let unitHeight = 13 * plant.scale
        let soilY = plant.base.yUnits + 0.04 * unitHeight
        let frame = CGSize(
            width: viewport.length(1.8 * unitHeight),
            height: viewport.length(1.4 * unitHeight)
        )
        let center = viewport.worldPoint(
            ScenePoint(xUnits: plant.base.xUnits, yUnits: soilY - 0.6 * unitHeight)
        )

        ZStack {
            GardenHealthHalo(health: plant.health, isSelected: isSelected, time: time)
                .frame(
                    width: viewport.length(isSelected ? 10 : 9),
                    height: viewport.length(isSelected ? 3.9 : 2.8)
                )
                .position(
                    x: frame.width / 2,
                    y: frame.height * Self.footAnchor.y + viewport.length(0.6)
                )
            if isNewlyAdded {
                PlantRippleHighlightView(
                    diameter: max(frame.width, frame.height) * 0.9,
                    onFinished: onRippleFinished
                )
                .position(x: frame.width / 2, y: frame.height * 0.5)
            }
            Image(usesSpeciesArt ? plant.gardenArtName : plant.artName)
                .resizable()
                .frame(width: frame.width, height: frame.height)
                .gardenSpeciesFade(usesSpeciesArt && plant.showsFadedSpeciesArt)
                .scaleEffect(x: 1, y: breathScale, anchor: Self.footAnchor)
                .rotationEffect(.degrees(swayDegrees), anchor: Self.footAnchor)
                .scaleEffect(hasAppeared ? 1 : 0.05, anchor: Self.footAnchor)
                .opacity(hasAppeared ? 1 : 0)
                .animation(growAnimation, value: hasAppeared)
        }
        .frame(width: frame.width, height: frame.height)
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
        .position(center)
    }

    private var phase: Double { Double(order) * 0.9 }

    private var swayDegrees: Double {
        switch plant.health {
        case .thriving:
            return 1.6 * GardenMotion.swing(time, period: 3.6, offset: phase)
        case .needsCare:
            return -1.2 + 0.9 * GardenMotion.swing(time, period: 5.2, offset: phase)
        case .recovering:
            return 1.1 * GardenMotion.swing(time, period: 4.4, offset: phase)
        }
    }

    /// Recovering plants gently stretch upward, like they are breathing.
    private var breathScale: CGFloat {
        guard plant.health == .recovering else {
            return 1
        }
        return 1 + 0.025 * CGFloat(GardenMotion.breathe(time, period: 2.2, offset: phase))
    }

    private var growAnimation: Animation {
        GardenAnim.lush.delay(0.08 * Double(order) + 0.08)
    }
}

// MARK: - Halo under a plant

/// The glow on the soil: a breathing ring when selected, an amber pulse when the plant needs care.
struct GardenHealthHalo: View {
    let health: PlantHealth
    let isSelected: Bool
    let time: Double

    var body: some View {
        let amount = GardenMotion.breathe(time, period: 1.6)
        if isSelected {
            Ellipse()
                .fill(GardenPalette.sunlight.opacity(0.45))
                .overlay(Ellipse().stroke(GardenPalette.canvas, lineWidth: 2))
                .scaleEffect(0.96 + 0.12 * amount)
                .opacity(0.7 + 0.25 * amount)
        } else if health == .needsCare {
            Ellipse()
                .fill(
                    RadialGradient(
                        colors: [health.tint.opacity(0.55), health.tint.opacity(0)],
                        center: .center,
                        startRadius: 0,
                        endRadius: 30
                    )
                )
                .scaleEffect(0.85 + 0.25 * amount)
                .opacity(0.45 + 0.45 * amount)
        } else {
            Color.clear
        }
    }
}

// MARK: - Gardener

/// A gardener shifting his weight. By default he stands by the cottage with a watering can.
struct GardenGardenerView: View {
    let viewport: GardenViewport
    let time: Double
    var asset = "garden-gardener"
    /// Top-left corner of the figure in scene units.
    var origin = ScenePoint(xUnits: 36.2, yUnits: 49.5)

    var body: some View {
        let frame = CGSize(width: viewport.length(9.6), height: viewport.length(15.4))
        let shift = GardenMotion.pulse(GardenMotion.cycle(time, period: 3.2))
        Image(asset)
            .resizable()
            .frame(width: frame.width, height: frame.height)
            .rotationEffect(.degrees(0.6 * shift), anchor: .bottom)
            .offset(y: -0.015 * frame.height * shift)
            .position(
                x: viewport.length(origin.xUnits) + frame.width / 2,
                y: viewport.length(origin.yUnits) + frame.height / 2
            )
            .allowsHitTesting(false)
    }
}

// MARK: - Previews
#Preview("Plant sprite") {
    GeometryReader { proxy in
        let viewport = GardenViewport(size: proxy.size)
        ZStack(alignment: .topLeading) {
            GardenPalette.canvas
            if let plant = GardenPlant.samples.first {
                GardenPlantSprite(
                    plant: plant,
                    viewport: viewport,
                    time: 0,
                    order: 0,
                    isSelected: true,
                    hasAppeared: true
                ) {}
            }
            GardenGardenerView(viewport: viewport, time: 0)
        }
    }
    .frame(width: 390, height: 780)
}
