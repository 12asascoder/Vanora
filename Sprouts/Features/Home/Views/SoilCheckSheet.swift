import SwiftUI

struct SoilCheckSheet: View {
    var plantName: String
    var onYes: () -> Void
    var onNotYet: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: SproutTheme.Space.medium) {
            Text("Is the top 2 inches dry?")
                .font(SproutTheme.Typeface.titleSmall())
                .foregroundStyle(SproutTheme.textPrimary)
            Text("Check \(plantName) with a finger before you water. Dry soil means it is time.")
                .font(SproutTheme.Typeface.body())
                .foregroundStyle(SproutTheme.textSecondary)
            SproutPrimaryButton(title: "Yes, water", action: onYes)
            SproutSecondaryButton(title: "Not yet", action: onNotYet)
        }
        .padding(SproutTheme.Space.wide)
        .presentationDetents([.height(280)])
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    SoilCheckSheet(plantName: "Money Plant", onYes: {}, onNotYet: {})
}
