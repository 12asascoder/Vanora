// xcode: set sdk=iOS

import SwiftUI

struct HomeStreakCard: View {
    var streakDays: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header
            Divider()
                .overlay(Theme.gardenEmptyDot.opacity(0.5))
            HomeStreakWeekRow(completedDays: streakDays, todayIndex: max(streakDays - 1, 0))
        }
        .padding(16)
        .background(
            Theme.gardenCard,
            in: RoundedRectangle(cornerRadius: Theme.GardenRadius.card, style: .continuous)
        )
        .gardenCardShadow()
    }

    private var header: some View {
        HStack(spacing: 10) {
            Image(systemName: "flame.fill")
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.gardenPrimary)
                .frame(width: 34, height: 34)
                .background(Theme.gardenIconFill, in: Circle())
                .accessibilityHidden(true)
            Text("\(streakDays) Day Care Streak!")
                .font(.headline.weight(.bold))
                .foregroundStyle(Theme.gardenInk)
            Spacer(minLength: 8)
            Text("Active")
                .font(.caption.weight(.bold))
                .foregroundStyle(Color.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Theme.gardenPrimary, in: Capsule())
        }
    }
}
