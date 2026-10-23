// xcode: set sdk=iOS

import SwiftUI

struct HomeDailyCareCard: View {
    var tasksLeft: Int
    var careNote: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("DAILY CARE")
                .font(.caption2.weight(.bold))
                .foregroundStyle(Theme.gardenPrimary)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Theme.gardenDailyPill, in: Capsule())
            Text("\(tasksLeft) tasks left today")
                .font(.title3.weight(.bold))
                .foregroundStyle(Theme.gardenInk)
            Text(careNote)
                .font(.subheadline)
                .foregroundStyle(Theme.gardenSubtitle)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Theme.gardenDaily,
            in: RoundedRectangle(cornerRadius: Theme.GardenRadius.card, style: .continuous)
        )
    }
}
