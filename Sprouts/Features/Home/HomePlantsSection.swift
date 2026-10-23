// xcode: set sdk=iOS

import SwiftUI

struct HomePlantsSection: View {
    var plants: [Plant]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.GardenSpace.item) {
            Text("My Plants")
                .font(.title2.weight(.semibold))
                .foregroundStyle(Theme.gardenSubtitle)
            ForEach(plants) { plant in
                PlantRowCard(plant: plant, style: .home)
            }
        }
    }
}
