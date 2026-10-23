// xcode: set sdk=iOS

import SwiftUI

struct PlantDetailView: View {
    var plantID: UUID

    var body: some View {
        GardenScroll {
            if let plant = GardenMockPlants.plant(id: plantID) {
                detail(plant)
            } else {
                Text("This plant is not in your garden.")
                    .font(.body)
                    .foregroundStyle(Theme.gardenSubtitle)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 40)
            }
        }
    }

    private func detail(_ plant: Plant) -> some View {
        VStack(alignment: .leading, spacing: Theme.GardenSpace.stack) {
            GardenNavHeader(
                title: plant.name,
                subtitle: "Plant since \(plant.detail.plantedSince) • \(plant.detail.scientificName)"
            )
            PlantDetailHero(plant: plant)
            PlantDetailInfoRow(plant: plant)
            PlantDetailCareGrid(tips: plant.detail.careTips)
        }
    }
}

#if DEBUG
#Preview("Plant Detail") {
    NavigationStack {
        PlantDetailView(plantID: GardenMockIDs.money)
    }
}
#endif
