import SwiftUI

struct DailyCareCard: View {
    var tasksLeft: Int
    var summary: String
    var isLoading: Bool
    var errorText: String?
    var retry: () -> Void

    var body: some View {
        GardenPanel(cornerRadius: 16) {
            VStack(alignment: .leading, spacing: SproutTheme.Space.small) {
                Text("Today in your garden")
                    .font(GardenType.roundedCaption(11))
                    .foregroundColor(Palette.terracotta.opacity(0.85))
                if isLoading {
                    HStack(spacing: SproutTheme.Space.small) {
                        ProgressView()
                            .tint(Palette.terracotta)
                        Text("Checking on your plants…")
                            .font(GardenType.roundedBody(15))
                            .foregroundColor(Palette.ink.opacity(0.65))
                    }
                } else if let errorText {
                    Text(errorText)
                        .font(GardenType.roundedBody(15))
                        .foregroundColor(Palette.terracotta)
                    Button("Try again", action: retry)
                        .font(GardenType.roundedBold(13))
                        .foregroundColor(Palette.terracotta)
                } else {
                    Text(titleText)
                        .font(GardenType.serifHeading(18))
                        .foregroundColor(Palette.ink)
                    if summary != titleText {
                        Text(summary)
                            .font(GardenType.roundedBody(15))
                            .foregroundColor(Palette.ink.opacity(0.65))
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(SproutTheme.Space.medium)
        }
    }

    private var titleText: String {
        if tasksLeft == 0 { return "All done, your garden is happy" }
        if tasksLeft == 1 { return "1 task left today" }
        return "\(tasksLeft) tasks left today"
    }
}

#Preview {
    VStack {
        DailyCareCard(
            tasksLeft: 2,
            summary: "Money Plant is feeling thirsty, and your Snake Plant misses the gentle sun.",
            isLoading: false,
            errorText: nil,
            retry: {}
        )
        DailyCareCard(
            tasksLeft: 0,
            summary: "All done, your garden is happy",
            isLoading: false,
            errorText: nil,
            retry: {}
        )
    }
    .padding()
    .background(Palette.skyTop)
}
