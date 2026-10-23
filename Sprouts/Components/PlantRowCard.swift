// xcode: set sdk=iOS

import SwiftUI

enum PlantRowStyle {
    case home
    case gardenAll
    case gardenPlain
}

struct PlantRowCard: View {
    var plant: Plant
    var style: PlantRowStyle

    var body: some View {
        HStack(spacing: Theme.GardenSpace.item) {
            thumb
            info
            Spacer(minLength: 4)
            trailing
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Theme.gardenCard, in: Capsule())
        .gardenCardShadow()
    }

    private var thumb: some View {
        PlantPhotoView(
            imageName: plant.imageName,
            symbolName: plant.symbolName,
            fallbackHue: plant.fallbackHue
        )
        .frame(width: Theme.GardenSize.thumb, height: Theme.GardenSize.thumb)
        .clipShape(Circle())
    }

    private var info: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(plant.name)
                .font(.headline.weight(.semibold))
                .foregroundStyle(Theme.gardenInk)
            Text(plant.location)
                .font(.subheadline)
                .foregroundStyle(Theme.gardenSubtitle)
            if style == .home, let home = plant.home {
                homeAlert(home)
            }
        }
    }

    @ViewBuilder
    private var trailing: some View {
        switch style {
        case .home:
            if let home = plant.home {
                actionCapsule(home)
            }
        case .gardenAll:
            HStack(spacing: 6) {
                PlantStatusBadge(status: plant.status)
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.gardenSubtitle)
            }
        case .gardenPlain:
            EmptyView()
        }
    }

    private func homeAlert(_ home: PlantHomeInfo) -> some View {
        HStack(spacing: 4) {
            Image(systemName: home.alertSymbol)
                .font(.caption2.weight(.semibold))
            Text(home.alert)
                .font(.caption.weight(.semibold))
        }
        .foregroundStyle(home.isUrgent ? Theme.gardenAlert : Theme.gardenSubtitle)
    }

    private func actionCapsule(_ home: PlantHomeInfo) -> some View {
        HStack(spacing: 6) {
            Image(systemName: home.actionSymbol)
            Text(home.action)
                .font(.subheadline.weight(.bold))
        }
        .foregroundStyle(Color.white)
        .padding(.horizontal, 14)
        .frame(minHeight: 40)
        .background(Theme.gardenMutedGreen, in: Capsule())
        .accessibilityLabel(home.action)
    }
}
