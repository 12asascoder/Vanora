import SwiftUI

struct PlantRowCard: View {
    var plant: GardenPlant
    var showsStatus: Bool = true
    var isSelected: Bool = false
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap, label: {
            HStack(spacing: SproutTheme.Space.compact) {
                plantThumb
                VStack(alignment: .leading, spacing: 2) {
                    Text(plant.displayTitle)
                        .font(PlantPotChrome.heading(16))
                        .foregroundColor(PlantPotChrome.ink)
                    Text(plant.scientificName)
                        .font(PlantPotChrome.caption(12))
                        .foregroundColor(PlantPotChrome.muted)
                    if showsStatus == false {
                        Text(plant.room)
                            .font(PlantPotChrome.caption(12))
                            .foregroundColor(PlantPotChrome.muted)
                    }
                }
                Spacer()
                if showsStatus {
                    statusChip
                }
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(PlantPotChrome.muted)
            }
            .padding(SproutTheme.Space.compact)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(PlantPotChrome.card.opacity(0.96))
            )
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(
                        isSelected ? PlantPotChrome.forest : PlantPotChrome.forest.opacity(0.08),
                        lineWidth: isSelected ? 2 : 1
                    )
            }
        })
        .buttonStyle(.plain)
    }

    private var plantThumb: some View {
        Image.sproutPlant(plant.imageName, photoData: plant.photoData)
            .resizable()
            .scaledToFill()
            .frame(width: SproutTheme.Size.plantThumb, height: SproutTheme.Size.plantThumb)
            .clipShape(Circle())
    }

    private var statusChip: some View {
        Text(plant.statusLabel)
            .font(PlantPotChrome.caption(11))
            .foregroundColor(plant.status == .healthy ? PlantPotChrome.forest : PlantPotChrome.ink)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                Capsule().fill(
                    plant.status == .healthy
                        ? PlantPotChrome.sage.opacity(0.45)
                        : PlantPotChrome.needsCare.opacity(0.35)
                )
            )
    }
}

struct GardenListRow: View {
    var plant: GardenPlant
    var showsStatus: Bool = true
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap, label: {
            HStack(spacing: SproutTheme.Space.compact) {
                gardenThumb(plant)
                VStack(alignment: .leading, spacing: 2) {
                    Text(plant.displayTitle)
                        .font(GardenType.serifHeading(15))
                        .foregroundColor(Palette.ink)
                    Text(plant.room)
                        .font(GardenType.roundedCaption(12))
                        .foregroundColor(Palette.ink.opacity(0.65))
                }
                Spacer()
                if showsStatus {
                    Text(plant.status == .healthy ? "Thriving" : "Needs care")
                        .font(PlantPotChrome.caption(11))
                        .foregroundColor(plant.status == .healthy ? PlantPotChrome.forest : PlantPotChrome.ink)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(
                            Capsule().fill(
                                plant.status == .healthy
                                    ? PlantPotChrome.sage.opacity(0.45)
                                    : PlantPotChrome.needsCare.opacity(0.35)
                            )
                        )
                }
                ChevronGlyph()
                    .stroke(
                        Palette.ink.opacity(0.35),
                        style: StrokeStyle(lineWidth: 1.8, lineCap: .round, lineJoin: .round)
                    )
                    .frame(width: 8, height: 12)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, SproutTheme.Space.medium)
            .padding(.vertical, SproutTheme.Space.compact)
            .background(Palette.cream.opacity(0.96))
            .clipShape(Capsule())
            .overlay(Capsule().stroke(Palette.woodLight.opacity(0.55), lineWidth: 0.7))
        })
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func gardenThumb(_ plant: GardenPlant) -> some View {
        if plant.photoData != nil {
            Image.sproutPlant(plant.imageName, photoData: plant.photoData)
                .resizable()
                .scaledToFill()
                .frame(width: 48, height: 48)
                .clipShape(Circle())
        } else {
            SproutLeafBadge(symbol: plant.leafSymbol)
        }
    }
}

struct SproutLeafBadge: View {
    var symbol: String

    var body: some View {
        ZStack {
            Circle()
                .fill(Palette.sage.opacity(0.35))
                .frame(width: 48, height: 48)
            LeafBadgeGlyph()
                .fill(Palette.terracotta)
                .frame(width: 18, height: 20)
        }
        .accessibilityHidden(true)
        .accessibilityLabel(symbol)
    }
}

private struct ChevronGlyph: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        return path
    }
}

private struct LeafBadgeGlyph: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.minY), control: CGPoint(x: rect.minX, y: rect.midY))
        path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.maxY), control: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}
