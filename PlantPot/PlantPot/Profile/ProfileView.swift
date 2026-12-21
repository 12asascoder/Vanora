import SwiftUI

// MARK: - Routes

/// Screens reached from Profile.
enum ProfileRoute: Hashable {
    case profile
    case wishlist
    case reminders
    case settings
    case location
    case account
    case help
}

/// Builds each Profile screen.
struct ProfileDestination: View {
    let route: ProfileRoute
    let app: AppModel
    @Binding var path: [ProfileRoute]
    let onAddPlant: (SetupMode) -> Void

    var body: some View {
        switch route {
        case .profile:
            ProfileView(app: app, path: $path)
        case .wishlist:
            WishlistView(app: app, path: $path, onAddPlant: onAddPlant)
        case .reminders:
            RemindersView(app: app, path: $path)
        case .settings:
            SettingsView(app: app, path: $path)
        case .location:
            LocationSpacesView(app: app, path: $path)
        case .account:
            AccountView(app: app, path: $path)
        case .help:
            HelpView(path: $path)
        }
    }
}

// MARK: - Profile

/// Who you are, how your garden is doing, and every setting.
struct ProfileView: View {
    let app: AppModel
    @Binding var path: [ProfileRoute]

    var body: some View {
        ProfilePage(title: "Profile", path: $path) {
            identityCard
            statsRow
            settingsCard
        }
    }

    private var settingsCard: some View {
        ProfileCard {
            Group {
                let wishlistCount = app.wishlistPlants.count + app.fertiliser.savedRecipes.count
                ProfileRow(
                    symbol: "bookmark", title: "My wishlist", subtitle: "Plants and recipes you saved for later",
                    detail: wishlistCount == 0 ? nil : "\(wishlistCount)"
                ) { path.append(.wishlist) }
                ProfileDivider()
                ProfileRow(symbol: "bell", title: "Care reminders", subtitle: app.reminders.summary) {
                    path.append(.reminders)
                }
                ProfileDivider()
                ProfileRow(
                    symbol: "slider.horizontal.3",
                    title: "Settings & preferences",
                    subtitle: "Look, sound and care defaults"
                ) {
                    path.append(.settings)
                }
            }
            Group {
                ProfileDivider()
                ProfileRow(symbol: "mappin.and.ellipse", title: "Location & spaces", subtitle: locationSummary) {
                    path.append(.location)
                }
                ProfileDivider()
                ProfileRow(
                    symbol: "lock", title: "Account & privacy",
                    subtitle: accountSummary
                ) { path.append(.account) }
                ProfileDivider()
                ProfileRow(
                    symbol: "questionmark.circle",
                    title: "Help & feedback",
                    subtitle: "Guides, questions, tell us anything"
                ) {
                    path.append(.help)
                }
            }
        }
    }

    private var statsRow: some View {
        HStack(spacing: 10) {
            stat(
                symbol: "leaf",
                tint: GardenPalette.sageSoft,
                ink: GardenPalette.forest,
                value: app.plants.count,
                label: "Plants"
            )
            stat(
                symbol: "flame.fill",
                tint: Color(gardenHex: 0xFBE3D3),
                ink: Color(gardenHex: 0xC8694A),
                value: app.streak,
                label: "Day streak"
            )
        }
    }

    private var accountSummary: String {
        app.profile.appleUserID == nil ? "Your garden lives only on this iPhone" : "Signed in with Apple"
    }

    private var growingSince: String {
        app.profile.joinedAt.formatted(.dateTime.month(.abbreviated).year())
    }

    private var locationSummary: String {
        let count = app.spaceSummaries.count
        return "\(app.profile.city ?? "No city yet") · \(count) \(count == 1 ? "space" : "spaces")"
    }

    private var identityCard: some View {
        VStack(spacing: 6) {
            Text(String(app.profile.displayName.prefix(1)).uppercased())
                .font(GardenFont.rounded(28, weight: .heavy))
                .foregroundStyle(GardenPalette.surface)
                .frame(width: 64, height: 64)
                .background(Circle().fill(GardenPalette.forest))
                .overlay(Circle().strokeBorder(GardenPalette.surface, lineWidth: 3))
            Text(app.profile.displayName)
                .font(GardenFont.rounded(22))
                .foregroundStyle(GardenPalette.ink)
            if let email = app.profile.email {
                Text(email)
                    .font(.system(size: 13))
                    .foregroundStyle(GardenPalette.inkSecondary)
            }
            Label(
                "\(app.profile.city ?? "Somewhere green") · growing since \(growingSince)",
                systemImage: "mappin"
            )
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(GardenPalette.okInk)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Capsule().fill(GardenPalette.okSoft))
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 22)
        .padding(.bottom, 18)
        .background(GardenPalette.surface)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(GardenPalette.border, lineWidth: 1)
        )
    }

    private func stat(symbol: String, tint: Color, ink: Color, value: Int, label: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(ink)
                .frame(width: 36, height: 36)
                .background(RoundedRectangle(cornerRadius: 11, style: .continuous).fill(tint))
            VStack(alignment: .leading, spacing: 0) {
                Text("\(value)")
                    .font(GardenFont.rounded(22))
                    .foregroundStyle(GardenPalette.ink)
                Text(label)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(GardenPalette.inkSecondary)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(GardenPalette.surface))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(GardenPalette.border, lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Page shell

/// A Profile sub-page: back button, centred title and scrolling content.
struct ProfilePage<Content: View, Trailing: View>: View {
    let title: String
    @Binding var path: [ProfileRoute]
    @ViewBuilder var content: () -> Content
    @ViewBuilder var trailing: () -> Trailing

    init(
        title: String,
        path: Binding<[ProfileRoute]>,
        @ViewBuilder content: @escaping () -> Content,
        @ViewBuilder trailing: @escaping () -> Trailing
    ) {
        self.title = title
        self._path = path
        self.content = content
        self.trailing = trailing
    }

    var body: some View {
        VStack(spacing: 0) {
            FertiliserTopBar(onBack: goBack) {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(GardenPalette.ink)
            } trailing: {
                trailing()
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    content()
                }
                .padding(.horizontal, 20)
                .padding(.top, 18)
                .padding(.bottom, 40)
            }
        }
        .background(GardenPalette.canvas.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    private func goBack() {
        if !path.isEmpty {
            path.removeLast()
        }
    }
}

extension ProfilePage where Trailing == ProfilePageClearTrailing {
    init(title: String, path: Binding<[ProfileRoute]>, @ViewBuilder content: @escaping () -> Content) {
        self.init(title: title, path: path, content: content) {
            ProfilePageClearTrailing()
        }
    }
}

struct ProfilePageClearTrailing: View {
    var body: some View {
        Color.clear.frame(width: 44, height: 44)
    }
}

// MARK: - Rows

/// White card grouping rows. Put `ProfileDivider()` between rows.
struct ProfileCard<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(spacing: 0) {
            content()
        }
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(GardenPalette.surface))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(GardenPalette.border, lineWidth: 1)
        )
    }
}

/// Hairline between rows in a `ProfileCard`, inset past the icon.
struct ProfileDivider: View {
    var body: some View {
        Rectangle()
            .fill(GardenPalette.border)
            .frame(height: 1)
            .padding(.leading, 64)
    }
}

/// Small rounded icon tile used at the start of rows.
struct ProfileIcon: View {
    let symbol: String

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 16, weight: .medium))
            .foregroundStyle(GardenPalette.forest)
            .frame(width: 36, height: 36)
            .background(RoundedRectangle(cornerRadius: 11, style: .continuous).fill(GardenPalette.sageSoft))
    }
}

/// Tappable row with an icon, title, subtitle, optional detail and a chevron.
struct ProfileRow: View {
    let symbol: String
    let title: String
    let subtitle: String
    var detail: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ProfileIcon(symbol: symbol)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(GardenPalette.ink)
                    Text(subtitle)
                        .font(.system(size: 13))
                        .foregroundStyle(GardenPalette.inkSecondary)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 4)
                if let detail {
                    Text(detail)
                        .font(.system(size: 13))
                        .foregroundStyle(GardenPalette.inkSecondary)
                }
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(GardenPalette.inkTertiary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Row with a switch.
struct ProfileToggleRow: View {
    let symbol: String
    let title: String
    let subtitle: String
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            HStack(spacing: 14) {
                ProfileIcon(symbol: symbol)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(GardenPalette.ink)
                    Text(subtitle)
                        .font(.system(size: 13))
                        .foregroundStyle(GardenPalette.inkSecondary)
                }
            }
        }
        .tint(GardenPalette.forest)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }
}

// MARK: - Previews
#Preview("Profile") {
    struct Host: View {
        @State private var path: [ProfileRoute] = []
        var body: some View {
            NavigationStack {
                ProfileView(app: .previewWithPlants(), path: $path)
            }
        }
    }
    return Host()
}
