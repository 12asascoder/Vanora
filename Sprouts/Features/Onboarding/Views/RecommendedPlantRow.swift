import SwiftUI

struct RecommendedPlantRow: View {
    var plant: CatalogPlant
    var selected: Bool
    var wishlisted: Bool
    var onToggle: () -> Void
    var onBookmark: () -> Void

    var body: some View {
        Button(action: {
            Haptics.selection()
            onToggle()
        }, label: {
            HStack(alignment: .center, spacing: SproutTheme.Space.compact) {
                plantThumb
                details
                Spacer(minLength: 4)
                trailingStatus
            }
            .padding(12)
            .background(SproutTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: SproutTheme.Radius.card, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: SproutTheme.Radius.card, style: .continuous)
                    .stroke(selected ? SproutTheme.stroke : Color.clear, lineWidth: 2)
            }
        })
        .buttonStyle(.plain)
    }

    private var plantThumb: some View {
        ZStack(alignment: .topLeading) {
            Image.sproutPlant(plant.imageName)
                .resizable()
                .scaledToFill()
                .frame(width: 64, height: 64)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            Button(action: {
                Haptics.tap()
                onBookmark()
            }, label: {
                Image(systemName: wishlisted ? "bookmark.fill" : "bookmark")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(SproutTheme.primary)
                    .padding(5)
                    .background(Color.white.opacity(0.92))
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            })
            .buttonStyle(.borderless)
            .padding(4)
        }
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(plant.name)
                    .font(SproutTheme.Typeface.heading())
                    .foregroundStyle(SproutTheme.textPrimary)
                    .lineLimit(1)
                Text(plant.scientificName)
                    .font(SproutTheme.Typeface.micro())
                    .foregroundStyle(SproutTheme.textTertiary)
                    .lineLimit(1)
            }
            Text(plant.summary)
                .font(SproutTheme.Typeface.caption())
                .foregroundStyle(SproutTheme.textSecondary)
                .lineLimit(2)
            HStack(spacing: 6) {
                ForEach(plant.tags, id: \.self) { tag in
                    Text(tag)
                        .font(SproutTheme.Typeface.chip())
                        .foregroundStyle(SproutTheme.textSecondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(SproutTheme.tagFill)
                        .clipShape(Capsule())
                }
            }
        }
    }

    @ViewBuilder
    private var trailingStatus: some View {
        if selected {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 28))
                .foregroundStyle(SproutTheme.primary)
        } else {
            VStack(spacing: 4) {
                ZStack {
                    Circle()
                        .stroke(SproutTheme.ringTrack, lineWidth: 4)
                    Circle()
                        .trim(from: 0, to: CGFloat(plant.suitability) / 100)
                        .stroke(
                            SproutTheme.primary,
                            style: StrokeStyle(lineWidth: 4, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                    Text("\(plant.suitability)%")
                        .font(SproutTheme.Typeface.micro())
                        .foregroundStyle(SproutTheme.primary)
                }
                .frame(width: 44, height: 44)
                Text("Suitable")
                    .font(SproutTheme.Typeface.micro())
                    .foregroundStyle(SproutTheme.primary)
            }
        }
    }
}

#Preview {
    RecommendedPlantRow(
        plant: MockPlantData.catalog()[0],
        selected: true,
        wishlisted: false,
        onToggle: {},
        onBookmark: {}
    )
    .padding()
    .sproutScreen()
}
