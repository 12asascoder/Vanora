// xcode: set sdk=iOS

import SwiftUI

struct PlantDetailHero: View {
    var plant: Plant

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            PlantPhotoView(
                imageName: plant.imageName,
                symbolName: plant.symbolName,
                fallbackHue: plant.fallbackHue
            )
            .frame(maxWidth: .infinity)
            .frame(minHeight: 210)
            .aspectRatio(1.55, contentMode: .fill)
            Text(plant.location.capitalized)
                .font(.caption.weight(.semibold))
                .foregroundStyle(Theme.gardenInk)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Theme.gardenCard.opacity(0.94), in: Capsule())
                .padding(12)
        }
        .clipShape(
            RoundedRectangle(cornerRadius: Theme.GardenRadius.image, style: .continuous)
        )
    }
}

struct PlantDetailInfoRow: View {
    var plant: Plant

    var body: some View {
        HStack(spacing: 10) {
            PlantInfoChip(
                symbolName: "calendar",
                title: "Next Drink",
                value: plant.detail.nextDrink
            )
            PlantInfoChip(
                symbolName: "sparkles",
                title: "Ideal Temp",
                value: plant.detail.idealTemp
            )
        }
    }
}

struct PlantDetailCareGrid: View {
    var tips: [CareGlanceItem]

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.GardenSpace.item) {
            Text("Care at a Glance")
                .font(.title3.weight(.bold))
                .foregroundStyle(Theme.gardenInk)
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(tips) { tip in
                    CareGlanceCard(item: tip)
                }
            }
        }
    }
}
