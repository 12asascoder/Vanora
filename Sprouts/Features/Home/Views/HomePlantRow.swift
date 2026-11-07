import SwiftUI

struct HomePlantRow: View {
    var plant: GardenPlant
    var card: CarePlantDay?
    var isActing: Bool
    var onOpen: () -> Void
    var onAction: () -> Void

    var body: some View {
        Button(action: onOpen) {
            GardenPanel(cornerRadius: 16) {
                HStack(spacing: SproutTheme.Space.compact) {
                    plantMark
                    VStack(alignment: .leading, spacing: 4) {
                        Text(plant.displayTitle)
                            .font(GardenType.serifHeading(16))
                            .foregroundColor(Palette.ink)
                        Text(card?.spaceName ?? plant.room)
                            .font(GardenType.roundedCaption(12))
                            .foregroundColor(Palette.ink.opacity(0.65))
                        if let alert = alertLine {
                            Text(alert.text)
                                .font(GardenType.roundedCaption(12))
                                .foregroundColor(Palette.terracotta)
                        }
                    }
                    Spacer()
                    actionButton
                }
                .padding(SproutTheme.Space.compact)
            }
        }
        .buttonStyle(.plain)
    }

    private var alertLine: HomeAlertCopy? {
        guard let task = card?.topTask else { return nil }
        if task.type == "water" {
            return HomeAlertCopy(text: "Needs water today")
        }
        if task.type == "move" {
            return HomeAlertCopy(text: task.reasonText ?? "Low light alert")
        }
        if task.type == "fertilise" {
            return HomeAlertCopy(text: "Feed due today")
        }
        return HomeAlertCopy(text: "Give it a quarter turn")
    }

    @ViewBuilder
    private var plantMark: some View {
        if plant.photoData != nil {
            Image.sproutPlant(plant.imageName, photoData: plant.photoData)
                .resizable()
                .scaledToFill()
                .frame(width: 48, height: 48)
                .clipShape(Circle())
        } else {
            ZStack {
                Circle()
                    .fill(Palette.sage.opacity(0.35))
                    .frame(width: 48, height: 48)
                PlantIllustrationView(
                    kind: PlantKind.inferred(from: plant.displayTitle),
                    status: .healthy,
                    height: 36,
                    growth: 1,
                    base: .pot,
                    phase: 0.3
                )
                .accessibilityHidden(true)
            }
        }
    }

    @ViewBuilder
    private var actionButton: some View {
        if let title = card?.buttonTitle, card?.topTask != nil {
            Button(action: onAction) {
                if isActing {
                    ProgressView()
                        .tint(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                } else {
                    Text(title)
                        .font(GardenType.roundedCaption(12))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                }
            }
            .background(Palette.terracotta)
            .clipShape(Capsule())
            .buttonStyle(.plain)
            .transition(.scale.combined(with: .opacity))
        }
    }
}

private struct HomeAlertCopy {
    var text: String
}

#Preview {
    HomePlantRow(
        plant: AppStore.preview.plants[0],
        card: nil,
        isActing: false,
        onOpen: {},
        onAction: {}
    )
    .padding()
    .background(Palette.skyTop)
}
