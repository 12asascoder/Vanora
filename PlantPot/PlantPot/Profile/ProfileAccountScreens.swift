import AuthenticationServices
import SwiftUI

// MARK: - Location & spaces

/// The garden's city and every spot plants live in.
struct LocationSpacesView: View {
    let app: AppModel
    @Binding var path: [ProfileRoute]

    @State private var service = LocationService()
    @State private var isAddingSpace = false
    @State private var newSpace = ""
    @State private var isChangingCity = false
    @State private var cityQuery = ""
    @State private var message: String?
    @State private var matches: [ResolvedPlace] = []

    var body: some View {
        ProfilePage(title: "Location & spaces", path: $path) {
            cityCard
            if let message {
                Text(message)
                    .font(.system(size: 13))
                    .foregroundStyle(GardenPalette.careInk)
            }
            Text("Your spaces")
                .gardenEyebrow()
                .padding(.top, 6)
            spacesList
            Button {
                isAddingSpace = true
            } label: {
                Label("Add a space", systemImage: "plus")
            }
            .buttonStyle(SetupButtonStyle(kind: .secondary, height: 48))
            Button(action: useCurrentLocation) {
                Label("Use my current location again", systemImage: "arrow.clockwise")
            }
            .buttonStyle(SetupButtonStyle(kind: .tertiary))
            .frame(maxWidth: .infinity)
        }
        .alert("Add a space", isPresented: $isAddingSpace) {
            TextField("e.g. Kitchen shelf", text: $newSpace)
            Button("Add") {
                app.addSpace(named: newSpace)
                newSpace = ""
            }
            Button("Cancel", role: .cancel) {
                newSpace = ""
            }
        }
        .alert("Change city", isPresented: $isChangingCity) {
            TextField("City name", text: $cityQuery)
            Button("Find", action: findCity)
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("We use your city for local weather and suggestions.")
        }
        .confirmationDialog("Which one?", isPresented: hasMatches, titleVisibility: .visible) {
            ForEach(matches, id: \.self) { place in
                Button(place.label) {
                    matches = []
                    app.setPlace(place)
                    message = nil
                }
            }
        }
    }

    private var hasMatches: Binding<Bool> {
        Binding(get: { matches.count > 1 }, set: { if $0 == false { matches = [] } })
    }

    private var cityCard: some View {
        HStack(spacing: 14) {
            Image(systemName: "mappin.and.ellipse")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Color(gardenHex: 0xC8694A))
                .frame(width: 40, height: 40)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color(gardenHex: 0xFBE3D3)))
            VStack(alignment: .leading, spacing: 2) {
                Text(
                    cityLine
                )
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(GardenPalette.ink)
                Text("Using your approximate location")
                    .font(.system(size: 13))
                    .foregroundStyle(GardenPalette.inkSecondary)
            }
            Spacer()
            Button("Change") {
                cityQuery = app.profile.city ?? ""
                isChangingCity = true
            }
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(GardenPalette.forest)
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(GardenPalette.surface))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(GardenPalette.border, lineWidth: 1)
        )
    }

    private var cityLine: String {
        let parts = [app.profile.city, app.profile.region].compactMap { $0 }
        return parts.isEmpty ? "No city yet" : parts.joined(separator: ", ")
    }

    private func spaceRow(_ space: SpaceSummary) -> some View {
        HStack(spacing: 14) {
            ProfileIcon(symbol: space.symbol)
            Text(space.name)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(GardenPalette.ink)
            Spacer()
            Text(space.plantCount == 1 ? "1 plant" : "\(space.plantCount) plants")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(GardenPalette.inkSecondary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }

    private func useCurrentLocation() {
        Task { @MainActor in
            do {
                let place = try await service.currentPlace()
                app.setPlace(place)
                message = nil
            } catch {
                message = "Location is off for Plant Pot. Use Change to type your city."
            }
        }
    }

    private func findCity() {
        let text = cityQuery.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else {
            return
        }
        Task { @MainActor in
            do {
                let found = try await service.places(named: text)
                if found.count == 1, let place = found.first {
                    app.setPlace(place)
                    message = nil
                } else {
                    matches = found
                }
            } catch {
                message = "We couldn’t find “\(text)”."
            }
        }
    }

    @ViewBuilder
    private var spacesList: some View {
        if app.spaceSummaries.isEmpty {
            Text("Spaces appear here as you add plants.")
                .font(.system(size: 15))
                .foregroundStyle(GardenPalette.inkSecondary)
        } else {
            ProfileCard {
                ForEach(Array(app.spaceSummaries.enumerated()), id: \.element.id) { index, space in
                    if index > 0 {
                        ProfileDivider()
                    }
                    spaceRow(space)
                }
            }
        }
    }
}

// MARK: - Account & privacy

/// Sign-in status, backup, policies, sign out and deleting everything.
struct AccountView: View {
    let app: AppModel
    @Binding var path: [ProfileRoute]

    @State private var confirmsDelete = false
    @State private var shownPolicy: PolicyPage?

    var body: some View {
        ProfilePage(title: "Account & privacy", path: $path) {
            signInCard
            ProfileCard {
                infoRow("Email", value: emailText)
                ProfileDivider()
                infoRow("Garden backup", value: backupText)
            }
            ProfileCard {
                ProfileRow(symbol: "lock", title: "Privacy policy", subtitle: "How we look after your data") {
                    shownPolicy = .privacy
                }
                ProfileDivider()
                ProfileRow(symbol: "info.circle", title: "Terms of use", subtitle: "The small print, kept short") {
                    shownPolicy = .terms
                }
            }
            if app.profile.appleUserID != nil {
                Button("Sign out") {
                    app.signOut()
                }
                .buttonStyle(SetupButtonStyle(kind: .tertiary))
                .frame(maxWidth: .infinity)
            }
            Button("Delete my garden data") {
                confirmsDelete = true
            }
            .buttonStyle(SetupButtonStyle(kind: .destructive, height: 48))
        }
        .confirmationDialog("Delete everything?", isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button("Delete my garden data", role: .destructive) {
                app.eraseEverything()
            }
        } message: {
            Text("Your plants, batches, streak and settings will be removed from this iPhone. This can’t be undone.")
        }
        .sheet(item: $shownPolicy) { page in
            PolicySheet(page: page)
        }
    }

    @ViewBuilder private var signInCard: some View {
        if app.profile.appleUserID != nil {
            HStack(spacing: 14) {
                Image(systemName: "apple.logo")
                    .font(.system(size: 20))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(.black))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Signed in with Apple")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(GardenPalette.ink)
                    Text(
                        "\(app.profile.displayName) · since \(sinceText)"
                    )
                        .font(.system(size: 13))
                        .foregroundStyle(GardenPalette.inkSecondary)
                }
                Spacer()
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(GardenPalette.surface))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(GardenPalette.border, lineWidth: 1)
            )
        } else if PlantPotFeatures.appleSignIn {
            signedOutCard
        }
    }

    private var sinceText: String {
        app.profile.joinedAt.formatted(.dateTime.month(.wide).year())
    }

    private var emailText: String {
        guard app.profile.appleUserID != nil else {
            return "Not shared"
        }
        guard let email = app.profile.email else {
            return "Hidden by Apple"
        }
        return email.contains("privaterelay") ? "Hidden by Apple" : email
    }

    private var backupText: String {
        guard app.profile.appleUserID != nil, let backup = app.lastBackup else {
            return "Only on this iPhone"
        }
        let time = backup.formatted(date: .omitted, time: .shortened).lowercased()
        if Calendar.current.isDateInToday(backup) {
            return "On · today \(time)"
        }
        return "On · \(backup.formatted(.dateTime.day().month()))"
    }

    private func infoRow(_ title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(GardenPalette.ink)
            Spacer()
            Text(value)
                .font(.system(size: 13))
                .foregroundStyle(GardenPalette.inkSecondary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
    }

    @ViewBuilder
    private var signedOutCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Not signed in")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(GardenPalette.ink)
            Text("Sign in to back up your garden if you change phones.")
                .font(.system(size: 13))
                .foregroundStyle(GardenPalette.inkSecondary)
            SignInWithAppleButton(.signIn) { request in
                request.requestedScopes = [.fullName, .email]
            } onCompletion: { result in
                guard case .success(let auth) = result,
                      let credential = auth.credential as? ASAuthorizationAppleIDCredential else {
                    return
                }
                app.signedIn(userID: credential.user, name: credential.fullName?.givenName, email: credential.email)
            }
            .signInWithAppleButtonStyle(.black)
            .frame(height: 48)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(GardenPalette.surface))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(GardenPalette.border, lineWidth: 1)
        )
    }
}

// MARK: - Previews
#Preview("Location spaces") {
    struct Host: View {
        @State private var path: [ProfileRoute] = []
        var body: some View {
            LocationSpacesView(app: .previewWithPlants(), path: $path)
        }
    }
    return Host()
}

#Preview("Account") {
    struct Host: View {
        @State private var path: [ProfileRoute] = []
        var body: some View {
            AccountView(app: .previewWithPlants(), path: $path)
        }
    }
    return Host()
}
