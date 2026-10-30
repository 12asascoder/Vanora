import SwiftUI

struct LocationPermissionView: View {
    @Bindable var store: AppStore
    @Bindable var model: OnboardingViewModel
    @State private var showManual = false
    @State private var isWorking = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            pinBadge
                .padding(.bottom, SproutTheme.Space.wide)
            Text("Let’s grow where\nyou are")
                .font(SproutTheme.Typeface.title())
                .foregroundStyle(SproutTheme.textPrimary)
                .multilineTextAlignment(.center)
            Text(
                "Your location helps Vanora understand your local weather "
                    + "and growing conditions, so we can recommend plants that "
                    + "suit your environment."
            )
            .font(SproutTheme.Typeface.body())
            .foregroundStyle(SproutTheme.textSecondary)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 8)
            .padding(.top, 10)
            VStack(alignment: .leading, spacing: SproutTheme.Space.large) {
                benefitRow(.weather)
                benefitRow(.matches)
            }
            .padding(.top, SproutTheme.Space.huge)
            if let error = store.locationService.errorMessage {
                Text(error)
                    .font(SproutTheme.Typeface.caption())
                    .foregroundStyle(SproutTheme.danger)
                    .multilineTextAlignment(.center)
                    .padding(.top, SproutTheme.Space.medium)
            }
            Spacer()
            Button("Maybe later") {
                model.step = .proceed
            }
            .font(SproutTheme.Typeface.bodyBold())
            .foregroundStyle(SproutTheme.primary)
            .padding(.bottom, SproutTheme.Space.compact)
            Button("Enter location manually") {
                showManual = true
            }
            .font(SproutTheme.Typeface.bodyBold())
            .foregroundStyle(SproutTheme.primary)
            .frame(maxWidth: .infinity, minHeight: 44)
            .padding(.bottom, SproutTheme.Space.medium)
            SproutPrimaryButton(
                title: isWorking ? "Finding you…" : "Allow Location",
                enabled: isWorking == false,
                action: allowLocation
            )
            .padding(.bottom, 28)
        }
        .padding(.horizontal, SproutTheme.Space.screen)
        .sheet(isPresented: $showManual) {
            ManualLocationSheet(
                onPick: { place in
                    showManual = false
                    Task { await save(place) }
                },
                onClose: { showManual = false }
            )
        }
    }

    private var pinBadge: some View {
        ZStack {
            Circle()
                .fill(Color.white.opacity(0.35))
                .frame(width: 168, height: 168)
            Circle()
                .fill(SproutTheme.locationRing.opacity(0.9))
                .frame(width: 118, height: 118)
            Circle()
                .fill(SproutTheme.featureIconFill)
                .frame(width: 72, height: 72)
            Image(systemName: "location.fill")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(SproutTheme.primary)
        }
    }

    private func benefitRow(_ item: LocationBenefit) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: item.symbol)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(SproutTheme.primary)
                .frame(width: 44, height: 44)
                .background(SproutTheme.card)
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(SproutTheme.Typeface.heading())
                    .foregroundStyle(SproutTheme.textPrimary)
                Text(item.subtitle)
                    .font(SproutTheme.Typeface.caption())
                    .foregroundStyle(SproutTheme.textSecondary)
            }
            Spacer(minLength: 0)
        }
    }

    private func allowLocation() {
        isWorking = true
        Task {
            await store.locationService.requestAndResolve()
            store.syncPlaceFromLocation()
            isWorking = false
            if store.locationService.place?.hasCoordinates == true {
                model.step = .proceed
            }
        }
    }

    private func save(_ place: PlaceSnapshot) async {
        isWorking = true
        await store.locationService.apply(place)
        store.syncPlaceFromLocation()
        isWorking = false
        model.step = .proceed
    }
}

private enum LocationBenefit {
    case weather
    case matches

    var symbol: String {
        switch self {
        case .weather: "cloud.sun.fill"
        case .matches: "leaf.fill"
        }
    }

    var title: String {
        switch self {
        case .weather: "Local weather"
        case .matches: "Better plant matches"
        }
    }

    var subtitle: String {
        switch self {
        case .weather: "Get care guidance based on your local conditions."
        case .matches: "Discover plants suited to your environment."
        }
    }
}

#Preview {
    LocationPermissionView(store: .preview, model: OnboardingViewModel())
        .sproutScreen()
}
