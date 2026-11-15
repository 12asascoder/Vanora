import SwiftUI

// MARK: - Tag layer

/// Paper tags floating above each visible plant, plus the brewing fertiliser tag.
struct GardenTagLayer: View {
    let viewport: GardenViewport
    let model: MyGardenViewModel
    /// Plants currently drawn in this scene (outdoor vs indoor).
    var plants: [GardenPlant]?
    let onSelect: (GardenPlant) -> Void

    private var taggedPlants: [GardenPlant] {
        plants ?? model.plants
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.clear
            ForEach(taggedPlants) { plant in
                if model.showsTag(for: plant) {
                    let tip = tipPoint(for: ScenePoint(xUnits: plant.base.xUnits, yUnits: plant.tagY))
                    tagButton(for: plant)
                        .gardenPinned(bottomCenter: tip)
                        .transition(.scale(scale: 0.5, anchor: anchor(at: tip)).combined(with: .opacity))
                }
            }
            if let brew = model.brew, model.showsBrewTag {
                GardenTagView(
                    title: brew.name,
                    subtitle: model.showsTagDetails ? brew.status : nil,
                    health: .thriving,
                    isSelected: false
                )
                .gardenPinned(bottomCenter: tipPoint(for: brew.tagPoint))
                .accessibilityElement(children: .combine)
                .transition(.opacity)
            }
        }
        .frame(width: viewport.size.width, height: viewport.size.height, alignment: .topLeading)
        .animation(GardenAnim.snappy, value: model.filter)
        .animation(GardenAnim.snappy, value: model.selectedPlantID)
        .animation(GardenAnim.soft, value: model.viewMode)
    }

    private func tagButton(for plant: GardenPlant) -> some View {
        let isSelected = model.selectedPlantID == plant.id
        return Button {
            onSelect(plant)
        } label: {
            GardenTagView(
                title: plant.name,
                subtitle: model.showsTagDetails || isSelected ? plant.tagSubtitle : nil,
                health: plant.health,
                isSelected: isSelected
            )
        }
        .buttonStyle(GardenPressStyle())
        .accessibilityLabel("\(plant.name), \(plant.health.title)")
        .accessibilityHint("Shows care details")
    }

    /// Scales tags in and out from their own pointer rather than the screen's centre.
    private func anchor(at point: CGPoint) -> UnitPoint {
        UnitPoint(
            x: point.x / max(viewport.size.width, 1),
            y: point.y / max(viewport.size.height, 1)
        )
    }

    /// The tag's pointer sits 6 pt below the tag's anchor point, like the design.
    private func tipPoint(for point: ScenePoint) -> CGPoint {
        let screen = viewport.screenPoint(point)
        return CGPoint(x: screen.x, y: screen.y + 6)
    }
}

// MARK: - Tag

/// A small paper tag with a pointer, showing a plant's name and status.
struct GardenTagView: View {
    let title: String
    let subtitle: String?
    let health: PlantHealth
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 1) {
            HStack(spacing: 5) {
                GardenStatusDot(health: health, pulses: health == .needsCare && !isSelected)
                Text(title)
                    .font(GardenFont.rounded(13.5))
                    .foregroundStyle(isSelected ? GardenPalette.surface : GardenPalette.ink)
            }
            if let subtitle {
                Text(subtitle)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(isSelected ? GardenPalette.surface.opacity(0.85) : GardenPalette.inkSecondary)
            }
        }
        .lineLimit(1)
        .padding(.horizontal, 10)
        .padding(.top, 5)
        .padding(.bottom, 6 + GardenTagShape.pointerHeight)
        .background(
            GardenTagShape()
                .fill(isSelected ? GardenPalette.forest : GardenPalette.canvas)
                .shadow(color: GardenPalette.shadow.opacity(0.14), radius: 6, y: 4)
        )
        .overlay(
            GardenTagShape()
                .stroke(isSelected ? GardenPalette.forest : GardenPalette.wood.opacity(0.6), lineWidth: 0.8)
        )
        .scaleEffect(isSelected ? 1.06 : 1, anchor: .bottom)
    }
}

/// Rounded tag body with a small pointer centred underneath.
struct GardenTagShape: Shape {
    nonisolated static let pointerHeight: CGFloat = 6
    nonisolated static let pointerWidth: CGFloat = 12
    var cornerRadius: CGFloat = 12

    nonisolated func path(in rect: CGRect) -> Path {
        let body = CGRect(
            x: rect.minX,
            y: rect.minY,
            width: rect.width,
            height: rect.height - Self.pointerHeight
        )
        let radius = min(cornerRadius, body.height / 2, body.width / 2)
        var path = Path()
        path.move(to: CGPoint(x: body.minX + radius, y: body.minY))
        path.addLine(to: CGPoint(x: body.maxX - radius, y: body.minY))
        path.addArc(
            center: CGPoint(x: body.maxX - radius, y: body.minY + radius), radius: radius,
            startAngle: .degrees(-90), endAngle: .degrees(0), clockwise: false
        )
        path.addLine(to: CGPoint(x: body.maxX, y: body.maxY - radius))
        path.addArc(
            center: CGPoint(x: body.maxX - radius, y: body.maxY - radius), radius: radius,
            startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false
        )
        path.addLine(to: CGPoint(x: body.midX + Self.pointerWidth / 2, y: body.maxY))
        path.addLine(to: CGPoint(x: body.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: body.midX - Self.pointerWidth / 2, y: body.maxY))
        path.addLine(to: CGPoint(x: body.minX + radius, y: body.maxY))
        path.addArc(
            center: CGPoint(x: body.minX + radius, y: body.maxY - radius), radius: radius,
            startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false
        )
        path.addLine(to: CGPoint(x: body.minX, y: body.minY + radius))
        path.addArc(
            center: CGPoint(x: body.minX + radius, y: body.minY + radius), radius: radius,
            startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false
        )
        path.closeSubpath()
        return path
    }
}

// MARK: - Status dot and pill

/// Coloured health dot. Plants that need care send out a slow ripple.
struct GardenStatusDot: View {
    let health: PlantHealth
    var diameter: CGFloat = 8
    var pulses = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isRippling = false

    var body: some View {
        Circle()
            .fill(health.tint)
            .frame(width: diameter, height: diameter)
            .background {
                if pulses && !reduceMotion {
                    Circle()
                        .stroke(health.tint, lineWidth: 1.5)
                        .scaleEffect(isRippling ? 2.4 : 1)
                        .opacity(isRippling ? 0 : 0.9)
                }
            }
            .onAppear {
                guard pulses else {
                    return
                }
                withAnimation(.easeOut(duration: 1.6).repeatForever(autoreverses: false)) {
                    isRippling = true
                }
            }
            .accessibilityHidden(true)
    }
}

/// Status pill used in the plant list.
struct GardenStatusPill: View {
    let health: PlantHealth

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(health.tint)
                .frame(width: 8, height: 8)
            Text(health.title)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(health.inkColor)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Capsule().fill(health.softFill))
        .fixedSize()
    }
}

// MARK: - Previews
#Preview("Garden tags") {
    VStack(spacing: 16) {
        GardenStatusPill(health: .thriving)
        GardenStatusPill(health: .needsCare)
        GardenStatusPill(health: .recovering)
        GardenStatusDot(health: .thriving, pulses: true)
    }
    .padding()
    .background(GardenPalette.canvas)
}
