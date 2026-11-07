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
            GardenPanel(cornerRadius: 16) {
                HStack(alignment: .center, spacing: SproutTheme.Space.compact) {
                    plantThumb
                    details
                    Spacer(minLength: 4)
                    trailingStatus
                }
                .padding(12)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(selected ? Palette.terracotta : Color.clear, lineWidth: 2)
            }
        })
        .buttonStyle(.plain)
        .accessibilityLabel("\(plant.name), \(plant.scientificName)")
        .accessibilityHint(plant.summary)
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
    }

    private var plantThumb: some View {
        ZStack(alignment: .topLeading) {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Palette.peach.opacity(0.35))
                    .frame(width: 64, height: 64)
                PlantIllustrationView(
                    kind: PlantKind.inferred(from: plant.name),
                    status: .healthy,
                    height: 52,
                    growth: 1,
                    base: .pot,
                    phase: 0.4
                )
                .accessibilityHidden(true)
            }
            Button(action: {
                Haptics.tap()
                onBookmark()
            }, label: {
                BookmarkMark(filled: wishlisted)
                    .stroke(Palette.terracotta, lineWidth: 1.4)
                    .background(
                        BookmarkMark(filled: wishlisted)
                            .fill(wishlisted ? Palette.terracotta.opacity(0.25) : Color.clear)
                    )
                    .frame(width: 10, height: 12)
                    .padding(5)
                    .background(Palette.cream.opacity(0.95))
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            })
            .buttonStyle(.borderless)
            .padding(4)
            .accessibilityLabel(wishlisted ? "Remove from wishlist" : "Add to wishlist")
        }
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(plant.name)
                    .font(GardenType.serifHeading(15))
                    .foregroundColor(Palette.ink)
                    .lineLimit(1)
                Text(plant.scientificName)
                    .font(GardenType.roundedCaption(10))
                    .foregroundColor(Palette.ink.opacity(0.45))
                    .lineLimit(1)
            }
            Text(plant.summary)
                .font(GardenType.roundedCaption(12))
                .foregroundColor(Palette.ink.opacity(0.65))
                .lineLimit(2)
            HStack(spacing: 6) {
                ForEach(plant.tags, id: \.self) { tag in
                    Text(tag)
                        .font(GardenType.roundedCaption(10))
                        .foregroundColor(Palette.ink.opacity(0.65))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Palette.sage.opacity(0.25))
                        .clipShape(Capsule())
                }
            }
        }
    }

    private var trailingStatus: some View {
        GardenSelectionMark(selected: selected)
    }

}

private struct BookmarkMark: Shape {
    var filled: Bool

    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY - rect.height * 0.28))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
