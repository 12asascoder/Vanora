// xcode: set sdk=iOS

import SwiftUI

struct HomeAddAccessory: View {
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.title3.weight(.bold))
                .foregroundStyle(Color.white)
                .frame(width: Theme.GardenSize.fab, height: Theme.GardenSize.fab)
                .background(Theme.gardenPrimary, in: Circle())
                .shadow(color: Theme.gardenPrimary.opacity(0.25), radius: 8, y: 4)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Add plant")
    }
}
