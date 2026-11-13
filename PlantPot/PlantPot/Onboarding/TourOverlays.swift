import SwiftUI

/// What happens at each stop of the tour: the gardener at work and tags telling the story.
struct TourOverlays: View {
    let stopIndex: Int
    let stage: Int
    let viewport: GardenViewport
    let time: Double

    var body: some View {
        ZStack(alignment: .topLeading) {
            switch stopIndex {
            case 0:
                dailyCare
            case 1:
                carePlans
            case 2:
                plantClinic
            case 3:
                plantFood
            default:
                EmptyView()
            }
        }
        .allowsHitTesting(false)
    }

    // MARK: - Stops

    @ViewBuilder private var dailyCare: some View {
        GardenGardenerView(viewport: viewport, time: time, origin: point(34.7, 49.1))
        StationEffectCanvas(viewport: viewport, time: time, effect: .strain, point: point(45.6, 54.4))
        if stage >= 1 {
            tag("Aloe vera", "Watered · next on Sunday", health: .thriving, at: point(43.5, 46))
        }
        if stage >= 2 {
            StationEffectCanvas(viewport: viewport, time: time, effect: .feed, point: point(43, 49))
        }
    }

    @ViewBuilder private var carePlans: some View {
        GardenGardenerView(viewport: viewport, time: time, origin: point(58.7, 77.6))
        if stage >= 1 && stage < 3 {
            StationEffectCanvas(viewport: viewport, time: time, effect: .strain, point: point(70.2, 82.6))
        }
        if stage == 3 {
            StationEffectCanvas(viewport: viewport, time: time, effect: .feed, point: point(73, 78))
        }
        tag("Tomato", tomatoLabel, health: tomatoHealth, at: point(73.5, 74.9))
        if stage >= 1 {
            rainChip
                .gardenPinned(topCenter: viewport.worldPoint(point(68, 74.5)))
        }
    }

    @ViewBuilder private var plantClinic: some View {
        GardenGardenerView(viewport: viewport, time: time, origin: point(27.6, 126.4))
        if stage < 2 {
            ScanRings(diameter: viewport.length(11), time: time)
                .position(viewport.worldPoint(point(21, 130.3)))
        }
        if stage >= 2 {
            StationEffectCanvas(viewport: viewport, time: time, effect: .feed, point: point(20, 125))
        }
        tag("Peace lily", lilyLabel, health: lilyHealth, at: point(21, 122))
    }

    @ViewBuilder private var plantFood: some View {
        if stage < 2 {
            GardenGardenerView(
                viewport: viewport,
                time: time,
                asset: "garden-gardener-basket",
                origin: point(59.5, 127.6)
            )
        }
        if stage == 0 {
            TossedScraps(viewport: viewport, time: time, origin: point(66.6, 133.2), includesCarrot: true)
            tag("Banana peel tea", "Tested recipe · ready in 7 days", health: .thriving, at: point(73, 131))
        }
        if stage == 1 {
            tag("Ready to use", "Dilute 1 : 5", health: .thriving, at: point(93, 136.5))
        }
        if stage == 2 {
            StationEffectCanvas(viewport: viewport, time: time, effect: .feed, point: point(83.5, 95.5))
            tag("Tomato", "Fed · flowering well", health: .thriving, at: point(83.5, 95.5))
        }
    }

    // MARK: - Story labels

    private var tomatoHealth: PlantHealth {
        stage < 2 ? .needsCare : (stage == 2 ? .recovering : .thriving)
    }

    private var tomatoLabel: String {
        stage < 2 ? "Water today · 500 ml" : (stage == 2 ? "Watered · perking up" : "Thriving")
    }

    private var lilyHealth: PlantHealth {
        stage < 2 ? .needsCare : (stage == 2 ? .recovering : .thriving)
    }

    private var lilyLabel: String {
        switch stage {
        case 0:
            return "Scanning leaves…"
        case 1:
            return "Sunscorch · 82% match"
        case 2:
            return "Treatment · day 3"
        default:
            return "Recovered"
        }
    }

    // MARK: - Pieces

    private var rainChip: some View {
        Label("Rain tomorrow · we’ll skip watering", systemImage: "drop")
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(GardenPalette.ink)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(Capsule().fill(GardenPalette.surface.opacity(0.95)))
            .shadow(color: GardenPalette.shadow.opacity(0.15), radius: 6, y: 4)
            .fixedSize()
    }

    private func tag(_ title: String, _ subtitle: String, health: PlantHealth, at spot: ScenePoint) -> some View {
        GardenTagView(title: title, subtitle: subtitle, health: health, isSelected: false)
            .gardenPinned(bottomCenter: viewport.worldPoint(spot))
            .transition(.scale(scale: 0.6).combined(with: .opacity))
    }

    private func point(_ xUnits: Double, _ yUnits: Double) -> ScenePoint {
        ScenePoint(xUnits: xUnits, yUnits: yUnits)
    }
}

/// Expanding rings and a dashed frame while a photo is being checked.
struct ScanRings: View {
    let diameter: CGFloat
    let time: Double

    var body: some View {
        ZStack {
            ForEach(0..<2, id: \.self) { ring in
                let progress = GardenMotion.cycle(time, period: 2.4, offset: Double(ring) * 1.2)
                Circle()
                    .stroke(GardenPalette.forest.opacity(0.45), lineWidth: 2)
                    .scaleEffect(0.4 + 1.2 * GardenMotion.easeOut(progress))
                    .opacity(0.9 * (1 - progress))
            }
            RoundedRectangle(cornerRadius: diameter * 0.18, style: .continuous)
                .strokeBorder(Color.white.opacity(0.95), style: StrokeStyle(lineWidth: 2, dash: [6, 5]))
                .padding(diameter * 0.1)
        }
        .frame(width: diameter, height: diameter)
    }
}

// MARK: - Previews
#Preview("Tour overlays") {
    GeometryReader { proxy in
        let viewport = GardenViewport(size: proxy.size)
        ZStack {
            GardenPalette.canvas
            TourOverlays(stopIndex: 2, stage: 1, viewport: viewport, time: 1.2)
            ScanRings(diameter: 120, time: 1.2)
                .frame(width: 120, height: 120)
        }
    }
    .frame(width: 390, height: 780)
}
