import SwiftUI

struct DailyCareCard: View {
    var tasksLeft: Int
    var summary: String
    var isLoading: Bool
    var errorText: String?
    var retry: () -> Void

    var body: some View {
        Group {
            if isLoading || errorText != nil {
                VStack(alignment: .leading, spacing: SproutTheme.Space.small) {
                    if isLoading {
                        HStack(spacing: SproutTheme.Space.small) {
                            ProgressView()
                                .tint(PlantPotChrome.forest)
                            Text("Checking on your plants…")
                                .font(PlantPotChrome.body(15))
                                .foregroundColor(PlantPotChrome.muted)
                        }
                    } else if let errorText {
                        Text(errorText)
                            .font(PlantPotChrome.body(15))
                            .foregroundColor(PlantPotChrome.ink)
                        Button("Try again", action: retry)
                            .font(PlantPotChrome.heading(13))
                            .foregroundColor(PlantPotChrome.forest)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(PlantPotChrome.card.opacity(0.94))
                )
            } else if summary != titleText {
                Text(summary)
                    .font(PlantPotChrome.body(14))
                    .foregroundColor(PlantPotChrome.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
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
    .background(PlantPotChrome.cream)
}
