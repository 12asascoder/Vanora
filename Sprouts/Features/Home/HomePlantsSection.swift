// xcode: set sdk=iOS

import SwiftUI

struct HomePlantsSection: View {
    var plants: [Plant]
    var onOpenCare: ((Plant) -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.GardenSpace.item) {
            Text("My Plants")
                .font(.title2.weight(.semibold))
                .foregroundStyle(Theme.gardenSubtitle)
            ForEach(plants) { plant in
                row(plant)
            }
        }
    }

    private func row(_ plant: Plant) -> some View {
        NavigationLink(value: GardenRoute.plant(plant.id)) {
            PlantRowCard(plant: plant, style: .home)
        }
        .buttonStyle(.plain)
        .gardenZoomSource(GardenRoute.plant(plant.id))
    }
}
