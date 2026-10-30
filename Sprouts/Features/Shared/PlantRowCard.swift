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
                        .font(SproutTheme.Typeface.heading())
                        .foregroundStyle(SproutTheme.textPrimary)
                    Text(plant.scientificName)
                        .font(SproutTheme.Typeface.caption())
                        .foregroundStyle(SproutTheme.textSecondary)
                    if showsStatus == false {
                        Text(plant.room)
                            .font(SproutTheme.Typeface.caption())
                            .foregroundStyle(SproutTheme.textTertiary)
                    }
                }
                Spacer()
                if showsStatus {
                    statusChip
                }
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(SproutTheme.textTertiary)
            }
            .padding(SproutTheme.Space.compact)
            .background(SproutTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: SproutTheme.Radius.row, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: SproutTheme.Radius.row, style: .continuous)
                    .stroke(isSelected ? SproutTheme.stroke : Color.clear, lineWidth: 2)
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
            .font(SproutTheme.Typeface.chip())
            .foregroundStyle(plant.status == .healthy ? SproutTheme.healthy : SproutTheme.attention)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(plant.status == .healthy ? SproutTheme.healthySoft : SproutTheme.attentionSoft)
            .clipShape(Capsule())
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
                        .font(SproutTheme.Typeface.heading())
                        .foregroundStyle(SproutTheme.textPrimary)
                    Text(plant.room)
                        .font(SproutTheme.Typeface.caption())
                        .foregroundStyle(SproutTheme.textSecondary)
                }
                Spacer()
                if showsStatus {
                    Text(plant.statusLabel)
                        .font(SproutTheme.Typeface.chip())
                        .foregroundStyle(plant.status == .healthy ? SproutTheme.primary : Color.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(plant.status == .healthy ? SproutTheme.healthySoft : SproutTheme.primary)
                        .clipShape(Capsule())
                }
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(SproutTheme.textTertiary)
            }
            .padding(.horizontal, SproutTheme.Space.medium)
            .padding(.vertical, SproutTheme.Space.compact)
            .background(SproutTheme.card)
            .clipShape(Capsule())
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
                .fill(SproutTheme.leafBadge)
                .frame(width: 48, height: 48)
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(SproutTheme.primary)
        }
    }
}
