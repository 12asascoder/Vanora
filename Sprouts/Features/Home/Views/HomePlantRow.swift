import SwiftUI

struct HomePlantRow: View {
    var plant: GardenPlant
    var card: CarePlantDay?
    var isActing: Bool
    var onOpen: () -> Void
    var onAction: () -> Void

    var body: some View {
        Button(action: onOpen) {
            HStack(spacing: SproutTheme.Space.compact) {
                plantMark
                VStack(alignment: .leading, spacing: 4) {
                    Text(plant.displayTitle)
                        .font(SproutTheme.Typeface.heading())
                        .foregroundStyle(SproutTheme.textPrimary)
                    Text(card?.spaceName ?? plant.room)
                        .font(SproutTheme.Typeface.caption())
                        .foregroundStyle(SproutTheme.textSecondary)
                    if let alert = alertLine {
                        Label(alert.text, systemImage: alert.symbol)
                            .font(SproutTheme.Typeface.caption())
                            .foregroundStyle(SproutTheme.danger)
                    }
                }
                Spacer()
                actionButton
            }
            .padding(SproutTheme.Space.compact)
            .background(SproutTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: SproutTheme.Radius.row, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var alertLine: HomeAlertCopy? {
        guard let task = card?.topTask else { return nil }
        if task.type == "water" {
            return HomeAlertCopy(symbol: "drop.fill", text: "Needs water today")
        }
        if task.type == "move" {
            return HomeAlertCopy(symbol: "sun.max.fill", text: task.reasonText ?? "Low light alert")
        }
        if task.type == "fertilise" {
            return HomeAlertCopy(symbol: "leaf.fill", text: "Feed due today")
        }
        return HomeAlertCopy(symbol: "arrow.triangle.2.circlepath", text: "Give it a quarter turn")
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
            SproutLeafBadge(symbol: plant.leafSymbol)
        }
    }

    @ViewBuilder
    private var actionButton: some View {
        if let title = card?.buttonTitle, let symbol = card?.buttonSymbol, card?.topTask != nil {
            Button(action: onAction) {
                if isActing {
                    ProgressView()
                        .tint(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                } else {
                    Label(title, systemImage: symbol)
                        .font(SproutTheme.Typeface.captionBold())
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                }
            }
            .background(SproutTheme.primary)
            .clipShape(Capsule())
            .buttonStyle(.plain)
            .transition(.scale.combined(with: .opacity))
        }
    }
}

private struct HomeAlertCopy {
    var symbol: String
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
    .background(SproutTheme.background)
}
