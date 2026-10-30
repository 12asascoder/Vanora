import SwiftUI

struct DailyCareCard: View {
    var tasksLeft: Int
    var summary: String
    var isLoading: Bool
    var errorText: String?
    var retry: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: SproutTheme.Space.small) {
            Text("Today in your garden")
                .font(SproutTheme.Typeface.chip())
                .foregroundStyle(SproutTheme.primary.opacity(0.7))
            if isLoading {
                HStack(spacing: SproutTheme.Space.small) {
                    ProgressView()
                        .tint(SproutTheme.primary)
                    Text("Checking on your plants…")
                        .font(SproutTheme.Typeface.body())
                        .foregroundStyle(SproutTheme.textSecondary)
                }
            } else if let errorText {
                Text(errorText)
                    .font(SproutTheme.Typeface.body())
                    .foregroundStyle(SproutTheme.danger)
                Button("Try again", action: retry)
                    .font(SproutTheme.Typeface.captionBold())
                    .foregroundStyle(SproutTheme.primary)
            } else {
                Text(titleText)
                    .font(SproutTheme.Typeface.titleSmall())
                    .foregroundStyle(SproutTheme.textPrimary)
                if summary != titleText {
                    Text(summary)
                        .font(SproutTheme.Typeface.body())
                        .foregroundStyle(SproutTheme.textSecondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(SproutTheme.Space.medium)
        .background(SproutTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: SproutTheme.Radius.card, style: .continuous))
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
    .background(SproutTheme.background)
}
