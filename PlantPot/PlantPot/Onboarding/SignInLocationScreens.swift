import AuthenticationServices
import SwiftUI

// MARK: - Sign in with Apple

/// "Save your garden": sign in with Apple to back up, or skip and keep everything on this iPhone.
struct SignInView: View {
    let app: AppModel
    let navigation: SetupNavigation

    @State private var didFail = false
    @State private var isSignedIn = false

    var body: some View {
        SetupScaffold(onBack: navigation.back, step: 2, headerHeight: 340, contentTop: 300) {
            SetupGardenHeader(focus: ScenePoint(xUnits: 31, yUnits: 40), unit: 6.6)
        } content: {
            Text("Save your garden, \(app.profile.displayName)")
                .font(GardenFont.rounded(28))
                .foregroundStyle(GardenPalette.ink)
            Text("Sign in with Apple to keep your plants safe across devices.")
                .font(.system(size: 15))
                .foregroundStyle(GardenPalette.inkSecondary)
            perk(
                symbol: "leaf",
                title: "Your plants, backed up",
                detail: "Care history and recovery plans stay safe if you change phones."
            )
            perk(
                symbol: "lock.shield",
                title: "Private by design",
                detail: "Apple can hide your email. We never see a password."
            )
            if didFail {
                SetupNotice(
                    symbol: "exclamationmark.triangle",
                    text: Text(
                        "\(Text("Sign in didn’t finish. ").bold())Try again, or skip and sign in later from Settings."
                    ),
                    tone: .warning
                )
                .transition(.opacity)
            }
        } actions: {
            signInButtons
            Text("You can skip for now — your garden stays on this iPhone.")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(GardenPalette.inkTertiary)
        }
        .animation(.easeInOut(duration: 0.25), value: didFail)
        .animation(.easeInOut(duration: 0.25), value: isSignedIn)
    }

    private func perk(symbol: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(GardenPalette.forest)
                .frame(width: 36, height: 36)
                .background(RoundedRectangle(cornerRadius: 11, style: .continuous).fill(GardenPalette.sageSoft))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(GardenPalette.ink)
                Text(detail)
                    .font(.system(size: 13))
                    .foregroundStyle(GardenPalette.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func configure(_ request: ASAuthorizationAppleIDRequest) {
        request.requestedScopes = [.fullName, .email]
    }

    private func complete(_ result: Result<ASAuthorization, Error>) {
        guard case .success(let authorization) = result,
              let credential = authorization.credential as? ASAuthorizationAppleIDCredential else {
            didFail = true
            return
        }
        let name = credential.fullName?.givenName
        app.signedIn(userID: credential.user, name: name, email: credential.email)
        didFail = false
        isSignedIn = true
    }

    @ViewBuilder
    private var signInButtons: some View {
        if isSignedIn {
            Button {
                navigation.push(.location)
            } label: {
                Label("Signed in · Continue", systemImage: "checkmark")
            }
            .buttonStyle(SetupButtonStyle())
        } else {
            GardenAppleSignInButton(onRequest: configure, onCompletion: complete)
            Button("Skip for now") {
                navigation.push(.location)
            }
            .buttonStyle(SetupButtonStyle(kind: .secondary))
        }
    }
}

/// Full-width primary that matches `SetupButtonStyle`, with Sign in with Apple as the hit target.
private struct GardenAppleSignInButton: View {
    let onRequest: (ASAuthorizationAppleIDRequest) -> Void
    let onCompletion: (Result<ASAuthorization, Error>) -> Void

    private let corner: CGFloat = 18
    private let height: CGFloat = 56

    var body: some View {
        ZStack {
            SignInWithAppleButton(.continue, onRequest: onRequest, onCompletion: onCompletion)
                .signInWithAppleButtonStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .opacity(0.018)

            Label("Continue with Apple", systemImage: "apple.logo")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(GardenPalette.surface)
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .background(
                    RoundedRectangle(cornerRadius: corner, style: .continuous)
                        .fill(GardenPalette.forest)
                )
                .allowsHitTesting(false)
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
        .contentShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel("Continue with Apple")
    }
}

// MARK: - Location

/// "Let's check your sky": finds the user's city for local weather and plant suggestions.
struct LocationStepView: View {
    let app: AppModel
    let navigation: SetupNavigation

    private enum Phase {
        case ask
        case locating
        case found
        case manual
    }

    @State private var phase: Phase = .ask
    @State private var query = ""
    @State private var message: String?
    @State private var service = LocationService()

    var body: some View {
        SetupScaffold(onBack: navigation.back, step: 3, headerHeight: 380, contentTop: 340) {
            ZStack(alignment: .topLeading) {
                SetupGardenHeader(focus: ScenePoint(xUnits: 70, yUnits: 46), unit: 5.6)
                weatherChip(symbol: "sun.max", text: "Sun · 7 h today").offset(x: 30, y: 150)
                weatherChip(symbol: "drop", text: "Rain tomorrow").offset(x: 206, y: 210)
                weatherChip(symbol: "thermometer.medium", text: "27°C · humid").offset(x: 70, y: 262)
            }
        } content: {
            phaseContent
        } actions: {
            phaseActions
        }
        .animation(.easeInOut(duration: 0.3), value: phase)
    }

    @ViewBuilder private var phaseContent: some View {
        switch phase {
        case .ask:
            Text("Grow where you are")
                .gardenEyebrow()
            title("Let’s check your sky")
            Text(
                """
                Your local sun, rain and temperature help us time watering, \
                warn about heatwaves and suggest plants that suit your climate.
                """
            )
                .font(.system(size: 15))
                .foregroundStyle(GardenPalette.inkSecondary)
            SetupNotice(symbol: "checkmark.shield", text: Text("We only use your approximate area and never share it."))
        case .locating:
            title("Finding your garden’s weather…")
            HStack(spacing: 12) {
                ProgressView()
                    .tint(GardenPalette.forest)
                Text("Waiting for permission and a weather fix.")
                    .font(.system(size: 15))
                    .foregroundStyle(GardenPalette.ink)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(GardenPalette.surface))
        case .found:
            Text("All set")
                .gardenEyebrow()
            title("Your garden is in \(app.profile.cityName)")
            LocationWeatherTiles(app: app)
        case .manual:
            manualEntry
        }
    }

    private var manualEntry: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Which city is your garden in?")
                .font(GardenFont.rounded(22))
                .foregroundStyle(GardenPalette.ink)
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(GardenPalette.inkTertiary)
                TextField("Search city", text: $query)
                    .textContentType(.addressCity)
                    .submitLabel(.search)
                    .onSubmit(findCity)
            }
            .padding(.horizontal, 16)
            .frame(height: 52)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(GardenPalette.surface))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(GardenPalette.forest, lineWidth: 2)
            )
            if let message {
                Text(message)
                    .font(.system(size: 13))
                    .foregroundStyle(GardenPalette.careInk)
            }
        }
    }

    @ViewBuilder private var phaseActions: some View {
        switch phase {
        case .ask:
            Button(action: allow) {
                Label("Allow location", systemImage: "location")
            }
            .buttonStyle(SetupButtonStyle())
            Button("Enter my city") { phase = .manual }
                .buttonStyle(SetupButtonStyle(kind: .secondary))
            Button("Do it later") { navigation.push(.begin) }
                .buttonStyle(SetupButtonStyle(kind: .tertiary))
        case .locating:
            EmptyView()
        case .found:
            Button("Continue") { navigation.push(.begin) }
                .buttonStyle(SetupButtonStyle())
            Button("Change city") { phase = .manual }
                .buttonStyle(SetupButtonStyle(kind: .tertiary))
        case .manual:
            Button("Find my city", action: findCity)
                .buttonStyle(SetupButtonStyle())
                .disabled(query.trimmingCharacters(in: .whitespaces).isEmpty)
            Button("Back") { phase = .ask }
                .buttonStyle(SetupButtonStyle(kind: .tertiary))
        }
    }

    private func title(_ text: String) -> some View {
        Text(text)
            .font(GardenFont.rounded(28))
            .foregroundStyle(GardenPalette.ink)
    }

    private func weatherChip(symbol: String, text: String) -> some View {
        Label(text, systemImage: symbol)
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(GardenPalette.ink)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Capsule().fill(GardenPalette.surface.opacity(0.95)))
            .shadow(color: GardenPalette.shadow.opacity(0.15), radius: 6, y: 4)
    }

    private func allow() {
        phase = .locating
        Task { @MainActor in
            do {
                let place = try await service.currentPlace()
                app.setPlace(place)
                phase = .found
            } catch {
                message = "Location is off for Plant Pot. Type your city instead."
                phase = .manual
            }
        }
    }

    private func findCity() {
        let text = query.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else {
            return
        }
        Task { @MainActor in
            do {
                let place = try await service.place(named: text)
                app.setPlace(place)
                message = nil
                phase = .found
            } catch {
                message = "We couldn’t find “\(text)”. Check the spelling and try again."
            }
        }
    }
}

/// Now, sun and rain for the chosen city, once the weather has loaded.
struct LocationWeatherTiles: View {
    let app: AppModel

    @State private var loadFailed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let weather = app.weather {
                HStack(spacing: 8) {
                    tile("Now", app.temperatureText(weather.temperature))
                    tile("Sun", "\(Int(weather.sunHours.rounded())) h")
                    tile("Rain", weather.rainTomorrow ? "Tomorrow" : "Dry")
                }
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(GardenPalette.surface))
            } else if loadFailed {
                HStack(spacing: 10) {
                    Image(systemName: "wifi.exclamationmark")
                        .foregroundStyle(GardenPalette.inkSecondary)
                    Text("Couldn’t load the weather.")
                        .font(.system(size: 13))
                        .foregroundStyle(GardenPalette.inkSecondary)
                    Button("Try again") {
                        Task { await load() }
                    }
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(GardenPalette.forest)
                }
            } else {
                HStack(spacing: 10) {
                    ProgressView()
                    Text("Loading this week’s weather…")
                        .font(.system(size: 13))
                        .foregroundStyle(GardenPalette.inkSecondary)
                }
            }
            Text("We’ll favour plants that suit your climate.")
                .font(.system(size: 13))
                .foregroundStyle(GardenPalette.inkSecondary)
        }
        .task(id: app.profile.city ?? "") { await load() }
    }

    private func load() async {
        guard app.weather == nil else {
            return
        }
        loadFailed = false
        loadFailed = await app.refreshWeather(force: true) == false
    }

    private func tile(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(GardenPalette.inkSecondary)
            Text(value)
                .font(GardenFont.rounded(19))
                .foregroundStyle(GardenPalette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(GardenPalette.sunken))
    }
}

// MARK: - Previews
#Preview("Sign in") {
    SignInView(app: AppModel(storageURL: nil), navigation: .preview)
}

#Preview("Location") {
    LocationStepView(app: AppModel(storageURL: nil), navigation: .preview)
}
