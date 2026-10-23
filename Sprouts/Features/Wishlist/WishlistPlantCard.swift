// xcode: set sdk=iOS

import SwiftUI

struct WishlistPlantCard: View {
    var item: WishlistPlant

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            photo
            Text(item.name)
                .font(.title3.weight(.bold))
                .foregroundStyle(Theme.gardenInk)
            Text(item.summary)
                .font(.subheadline)
                .foregroundStyle(Theme.gardenSubtitle)
            lightChip
            NavigationLink(value: GardenRoute.plant(item.plantID)) {
                Text("View Plant")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(Color.white)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 48)
                    .background(Theme.gardenPrimary, in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .background(
            Theme.gardenCard,
            in: RoundedRectangle(cornerRadius: Theme.GardenRadius.card, style: .continuous)
        )
        .gardenCardShadow()
    }

    private var photo: some View {
        ZStack {
            PlantPhotoView(
                imageName: item.imageName,
                symbolName: item.symbolName,
                fallbackHue: item.fallbackHue
            )
            VStack {
                HStack {
                    Spacer()
                    bookmark
                }
                Spacer()
                HStack {
                    categoryTag
                    Spacer()
                }
            }
            .padding(10)
        }
        .frame(maxWidth: .infinity)
        .frame(minHeight: 168)
        .aspectRatio(1.55, contentMode: .fit)
        .clipShape(
            RoundedRectangle(cornerRadius: Theme.GardenRadius.nested, style: .continuous)
        )
    }

    private var categoryTag: some View {
        Text(item.category)
            .font(.caption.weight(.semibold))
            .foregroundStyle(Theme.gardenInk)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Theme.gardenCard.opacity(0.94), in: Capsule())
    }

    private var bookmark: some View {
        Image(systemName: "bookmark.fill")
            .font(.caption.weight(.bold))
            .foregroundStyle(Theme.gardenPrimary)
            .frame(width: 32, height: 32)
            .background(Theme.gardenCard, in: Circle())
            .accessibilityLabel("Saved")
    }

    private var lightChip: some View {
        HStack(spacing: 6) {
            Image(systemName: "sun.max.fill")
            Text(item.lightInfo)
                .font(.caption.weight(.semibold))
        }
        .foregroundStyle(Theme.gardenInk)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Theme.gardenIconFill, in: Capsule())
    }
}

struct WishlistFilledState: View {
    var items: [WishlistPlant]

    var body: some View {
        VStack(spacing: 14) {
            ForEach(items) { item in
                WishlistPlantCard(item: item)
            }
        }
    }
}
