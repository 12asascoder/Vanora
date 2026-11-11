import SwiftUI

struct ProfileView: View {
    @Bindable var store: AppStore
    @Binding var path: NavigationPath
    @Environment(\.dismiss) private var dismiss

    private var displayName: String {
        store.greetingName == "there" ? "Riya" : store.greetingName
    }

    private var initial: String {
        String(displayName.prefix(1)).uppercased()
    }

    private var tasksToday: Int {
        store.plants.filter { $0.status != .healthy }.count + max(store.profile.dayStreak > 0 ? 1 : 0, 0)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                header
                identityCard
                rows
            }
            .padding(.horizontal, SproutTheme.Space.screen)
            .padding(.bottom, 36)
        }
        .plantPotStageScreen()
        .sproutHideNavBar()
        .sproutInteractivePop()
    }

    private var header: some View {
        HStack {
            SproutBackButton { dismiss() }
            Spacer()
            Text("Profile")
                .font(PlantPotChrome.title(24))
                .foregroundColor(PlantPotChrome.ink)
            Spacer()
            Color.clear.frame(width: 40, height: 40)
        }
        .padding(.top, SproutTheme.Space.compact)
    }

    private var identityCard: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(PlantPotChrome.forest)
                    .frame(width: 64, height: 64)
                Text(initial)
                    .font(PlantPotChrome.title(26))
                    .foregroundColor(.white)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text(displayName)
                    .font(PlantPotChrome.heading(20))
                    .foregroundColor(PlantPotChrome.ink)
                HStack(spacing: 10) {
                    statChip("\(store.plants.count) plants")
                    statChip("\(max(tasksToday, store.profile.dayStreak > 0 ? 4 : 0)) tasks today")
                }
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(plantPotCardFill)
        .overlay(plantPotCardStroke)
    }

    private func statChip(_ text: String) -> some View {
        Text(text)
            .font(PlantPotChrome.caption(12))
            .foregroundColor(PlantPotChrome.ink)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Capsule().fill(PlantPotChrome.sage.opacity(0.35)))
    }

    private var rows: some View {
        VStack(spacing: 10) {
            ProfileRow(symbol: "bookmark", title: "My wishlist", subtitle: "Plants you are ready to grow") {
                path.append(ProfileRoute.wishlist)
            }
            ProfileRow(symbol: "bell", title: "Care reminders", subtitle: reminderSubtitle) {
                path.append(ProfileRoute.reminders)
            }
            ProfileRow(
                symbol: "slider.horizontal.3",
                title: "Settings & preferences",
                subtitle: "Name, haptics and garden motion"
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
                subtitle: "Sign-in, backup and policies"
            ) {
                path.append(ProfileRoute.account)
            }
            ProfileRow(
                symbol: "questionmark.circle",
                title: "Help & feedback",
                subtitle: "Answers and a note to us"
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

    private var plantPotCardFill: some View {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
            .fill(PlantPotChrome.card.opacity(0.96))
    }

    private var plantPotCardStroke: some View {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
            .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
    }
}

struct ProfileRow: View {
    var symbol: String
    var title: String
    var subtitle: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: symbol)
                    .foregroundColor(PlantPotChrome.forest)
                    .frame(width: 24)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(PlantPotChrome.heading(16))
                        .foregroundColor(PlantPotChrome.ink)
                    Text(subtitle)
                        .font(PlantPotChrome.caption(12))
                        .foregroundColor(PlantPotChrome.muted)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(PlantPotChrome.muted)
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(PlantPotChrome.card.opacity(0.96))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
            )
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
        .environmentObject(GardenStore())
}
