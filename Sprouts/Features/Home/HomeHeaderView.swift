// xcode: set sdk=iOS

import SwiftUI

struct HomeHeaderView: View {
    var greeting: HomeGreeting
    var displayName: String
    var onAdd: () -> Void = {}

    var body: some View {
        HStack(alignment: .top, spacing: Theme.GardenSpace.tight) {
            VStack(alignment: .leading, spacing: 2) {
                Text(greeting.hello)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(Theme.gardenInk)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .allowsTightening(true)
                Text(resolvedName)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(Theme.gardenInk)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                Text(greeting.weatherLine)
                    .font(.subheadline)
                    .foregroundStyle(Theme.gardenSubtitle)
                    .padding(.top, 4)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button(action: onAdd) {
                Image(systemName: "plus")
                    .font(.body.weight(.bold))
                    .foregroundStyle(Color.white)
                    .frame(width: Theme.GardenSize.avatar, height: Theme.GardenSize.avatar)
                    .background(Theme.gardenPrimary, in: Circle())
                    .shadow(color: Color.black.opacity(0.06), radius: 6, y: 2)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Add plant")
            NavigationLink(value: GardenRoute.profile) {
                ProfileAvatarGlyph()
            }
            .buttonStyle(.plain)
            .gardenZoomSource(GardenRoute.profile)
        }
    }

    private var resolvedName: String {
        displayName.isEmpty ? greeting.name : displayName
    }
}
