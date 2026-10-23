// xcode: set sdk=iOS

import SwiftUI

struct CareGlanceCard: View {
    var item: CareGlanceItem

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                iconCircle
                Spacer()
                Text(item.label)
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(Theme.gardenSubtitle)
            }
            Text(item.value)
                .font(.title3.weight(.bold))
                .foregroundStyle(Theme.gardenInk)
            Text(item.caption)
                .font(.caption)
                .foregroundStyle(Theme.gardenSubtitle)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Theme.gardenCard,
            in: RoundedRectangle(cornerRadius: Theme.GardenRadius.nested, style: .continuous)
        )
    }

    private var iconCircle: some View {
        Image(systemName: item.symbolName)
            .font(.body.weight(.semibold))
            .foregroundStyle(iconColor)
            .frame(width: 36, height: 36)
            .background(iconFill, in: Circle())
            .accessibilityHidden(true)
    }

    private var iconColor: Color {
        item.tint == .cleaning ? Theme.gardenCleaning : Theme.gardenPrimary
    }

    private var iconFill: Color {
        item.tint == .cleaning ? Theme.gardenCleaningFill : Theme.gardenIconFill
    }
}

struct PlantInfoChip: View {
    var symbolName: String
    var title: String
    var value: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: symbolName)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.gardenPrimary)
                .frame(width: 36, height: 36)
                .background(Theme.gardenIconFill, in: Circle())
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(Theme.gardenSubtitle)
                Text(value)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Theme.gardenInk)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Theme.gardenCardSoft,
            in: RoundedRectangle(cornerRadius: Theme.GardenRadius.nested, style: .continuous)
        )
    }
}
