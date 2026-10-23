// xcode: set sdk=iOS

import SwiftUI

struct ProfileHeaderBlock: View {
    var profile: UserProfileInfo

    var body: some View {
        VStack(spacing: 8) {
            avatar
            Text(profile.name)
                .font(.title2.weight(.bold))
                .foregroundStyle(Theme.gardenInk)
            Text(profile.email)
                .font(.subheadline)
                .foregroundStyle(Theme.gardenSubtitle)
        }
        .frame(maxWidth: .infinity)
    }

    private var avatar: some View {
        ZStack(alignment: .bottomTrailing) {
            Image(systemName: "person.fill")
                .font(.system(size: 42, weight: .medium))
                .foregroundStyle(Theme.gardenPrimary)
                .frame(width: 108, height: 108)
                .background(Theme.gardenCard, in: Circle())
                .shadow(color: Color.black.opacity(0.06), radius: 8, y: 3)
            Image(systemName: "camera.fill")
                .font(.caption.weight(.bold))
                .foregroundStyle(Color.white)
                .frame(width: 30, height: 30)
                .background(Theme.gardenPrimary, in: Circle())
                .offset(x: 2, y: 2)
        }
        .accessibilityLabel("Profile photo")
    }
}

struct ProfileStatsRow: View {
    var profile: UserProfileInfo

    var body: some View {
        HStack(spacing: 10) {
            statCard("\(profile.plantCount)", "Plants")
            statCard("\(profile.streakDays)", "Day streak")
            statCard("\(profile.badgeCount)", "Badges")
        }
    }

    private func statCard(_ value: String, _ caption: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title.weight(.bold))
                .foregroundStyle(Theme.gardenInk)
            Text(caption)
                .font(.caption)
                .foregroundStyle(Theme.gardenSubtitle)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            Theme.gardenCard,
            in: RoundedRectangle(cornerRadius: Theme.GardenRadius.nested, style: .continuous)
        )
        .gardenCardShadow()
    }
}

struct ProfileWinCard: View {
    var profile: UserProfileInfo

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "rosette")
                .font(.title3.weight(.semibold))
                .foregroundStyle(Theme.gardenPrimary)
                .frame(width: 36, height: 36)
                .background(Theme.gardenIconFill, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(profile.latestWinTitle)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(Theme.gardenInk)
                Text(profile.latestWinSubtitle)
                    .font(.subheadline)
                    .foregroundStyle(Theme.gardenSubtitle)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(
            Theme.gardenCardSoft,
            in: RoundedRectangle(cornerRadius: Theme.GardenRadius.card, style: .continuous)
        )
    }
}
