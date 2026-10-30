import SwiftUI

struct MovePlantSheet: View {
    var plantName: String
    var spaces: [CareSpace]
    var suggestedId: String?
    var onChoose: (CareSpace) -> Void

    private var ordered: [CareSpace] {
        spaces.sorted { lhs, rhs in
            if lhs.id == suggestedId { return true }
            if rhs.id == suggestedId { return false }
            return lhs.name < rhs.name
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SproutTheme.Space.medium) {
            Text("Move \(plantName)")
                .font(SproutTheme.Typeface.titleSmall())
                .foregroundStyle(SproutTheme.textPrimary)
            Text(
                "Houseplants settle after a move. We only ask when another saved room "
                    + "is clearly kinder, and not again for a few weeks."
            )
                .font(SproutTheme.Typeface.body())
                .foregroundStyle(SproutTheme.textSecondary)
            ForEach(ordered) { space in
                Button {
                    onChoose(space)
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(space.name)
                                .font(SproutTheme.Typeface.heading())
                                .foregroundStyle(SproutTheme.textPrimary)
                            Text(space.lightLevel?.replacingOccurrences(of: "_", with: " ") ?? "Light not set")
                                .font(SproutTheme.Typeface.caption())
                                .foregroundStyle(SproutTheme.textSecondary)
                        }
                        Spacer()
                        if space.id == suggestedId {
                            Text("Suggested")
                                .font(SproutTheme.Typeface.chip())
                                .foregroundStyle(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(SproutTheme.primary)
                                .clipShape(Capsule())
                        }
                    }
                    .padding(SproutTheme.Space.compact)
                    .background(SproutTheme.cardCream)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(SproutTheme.Space.wide)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    MovePlantSheet(
        plantName: "Snake Plant",
        spaces: [
            CareSpace(
                id: "1",
                name: "Living room",
                lightLevel: "bright_indirect",
                hasDirectSun: false,
                isOutdoor: false,
                isSuggested: true
            )
        ],
        suggestedId: "1",
        onChoose: { _ in }
    )
}
