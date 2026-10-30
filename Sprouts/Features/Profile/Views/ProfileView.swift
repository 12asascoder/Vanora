import SwiftUI

struct ProfileView: View {
    @Bindable var store: AppStore
    @Binding var path: NavigationPath
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(spacing: SproutTheme.Space.medium) {
                header
                avatar
                stats
                winCard
                rows
            }
            .padding(.horizontal, SproutTheme.Space.screen)
            .padding(.bottom, 36)
        }
        .sproutScreen()
        .sproutHideNavBar()
        .sproutInteractivePop()
    }

    private var header: some View {
        HStack {
            SproutBackButton { dismiss() }
            Spacer()
            Text("Profile")
                .font(SproutTheme.Typeface.title())
                .foregroundStyle(SproutTheme.textPrimary)
            Spacer()
            Color.clear.frame(width: SproutTheme.Size.backButton, height: SproutTheme.Size.backButton)
        }
        .padding(.top, SproutTheme.Space.compact)
    }

    private var avatar: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(SproutTheme.card)
                    .frame(width: 88, height: 88)
                Image(systemName: "person.crop.circle.fill")
                    .font(.system(size: 72))
                    .foregroundStyle(SproutTheme.primary)
            }
            Text(store.greetingName == "there" ? "Rajni" : store.greetingName)
                .font(SproutTheme.Typeface.titleSmall())
                .foregroundStyle(SproutTheme.textPrimary)
            Text(store.session.email.isEmpty ? "rajni@example.com" : store.session.email)
                .font(SproutTheme.Typeface.caption())
                .foregroundStyle(SproutTheme.textSecondary)
        }
    }

    private var stats: some View {
        HStack(spacing: SproutTheme.Space.compact) {
            stat("\(store.plants.count)", "Plants")
            stat("\(store.profile.dayStreak)", "Day streak")
            stat("\(store.profile.badgeCount)", "Badges")
        }
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(SproutTheme.Typeface.titleSmall())
                .foregroundStyle(SproutTheme.textPrimary)
            Text(label)
                .font(SproutTheme.Typeface.micro())
                .foregroundStyle(SproutTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(SproutTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: SproutTheme.Radius.small, style: .continuous))
    }

    private var winCard: some View {
        HStack {
            Image(systemName: "medal.fill")
                .foregroundStyle(SproutTheme.primary)
            VStack(alignment: .leading, spacing: 2) {
                Text("Your latest win: \(store.profile.latestWin)")
                    .font(SproutTheme.Typeface.bodyBold())
                    .foregroundStyle(SproutTheme.textPrimary)
                Text(store.profile.latestWinDetail)
                    .font(SproutTheme.Typeface.caption())
                    .foregroundStyle(SproutTheme.textSecondary)
            }
            Spacer()
        }
        .padding()
        .background(SproutTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: SproutTheme.Radius.card, style: .continuous))
    }

    private var rows: some View {
        VStack(spacing: SproutTheme.Space.compact) {
            ProfileRow(symbol: "bookmark", title: "My Wishlist", subtitle: "Plants you are ready to grow") {
                path.append(ProfileRoute.wishlist)
            }
            ProfileRow(symbol: "bell", title: "Care reminders", subtitle: reminderSubtitle) {
                path.append(ProfileRoute.reminders)
            }
            ProfileRow(
                symbol: "slider.horizontal.3",
                title: "Settings & Preferences",
                subtitle: "Manage look and care defaults"
            ) {
                path.append(ProfileRoute.settings)
            }
            ProfileRow(
                symbol: "mappin.and.ellipse",
                title: "Location & spaces",
                subtitle: store.profile.locationName
            ) {
                path.append(ProfileRoute.location)
            }
            ProfileRow(
                symbol: "lock",
                title: "Account & privacy",
                subtitle: "Manage sign-in and preferences"
            ) {
                path.append(ProfileRoute.account)
            }
            ProfileRow(
                symbol: "questionmark.circle",
                title: "Help & feedback",
                subtitle: "We are here to help you grow"
            ) {
                path.append(ProfileRoute.help)
            }
        }
    }

    private var reminderSubtitle: String {
        let hour = store.reminders.hour
        let minute = store.reminders.minute
        let suffix = hour >= 12 ? "PM" : "AM"
        let display = hour % 12 == 0 ? 12 : hour % 12
        return String(format: "Daily at %d:%02d %@", display, minute, suffix)
    }
}

struct ProfileRow: View {
    var symbol: String
    var title: String
    var subtitle: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: SproutTheme.Space.compact) {
                Image(systemName: symbol)
                    .foregroundStyle(SproutTheme.primary)
                    .frame(width: 24)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(SproutTheme.Typeface.heading())
                        .foregroundStyle(SproutTheme.textPrimary)
                    Text(subtitle)
                        .font(SproutTheme.Typeface.caption())
                        .foregroundStyle(SproutTheme.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(SproutTheme.textTertiary)
            }
            .padding()
            .background(SproutTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: SproutTheme.Radius.card, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

struct ProfileDestination: View {
    var route: ProfileRoute
    @Bindable var store: AppStore

    var body: some View {
        switch route {
        case .wishlist: WishlistView(store: store)
        case .reminders: CareRemindersView(store: store)
        case .settings: SettingsView(store: store)
        case .location: LocationSpacesView(store: store)
        case .account: AccountPrivacyView(store: store)
        case .help: HelpFeedbackView(store: store)
        }
    }
}

#Preview {
    ProfileView(store: .preview, path: .constant(NavigationPath()))
}
