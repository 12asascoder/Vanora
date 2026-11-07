import SwiftUI

struct LocationPermissionView: View {
    @Bindable var store: AppStore
    @Bindable var model: OnboardingViewModel
    @State private var showManual = false
    @State private var isWorking = false

    var body: some View {
        VStack(spacing: 0) {
            OnboardingTopBar(
                step: .location,
                featurePage: model.featurePage,
                featureCount: model.features.count,
                onBack: { model.step = .features }
            )

            Spacer(minLength: 8)

            weatherCallouts
                .padding(.horizontal, 20)

            Spacer(minLength: 12)

            bottomCard
        }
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

    private var weatherCallouts: some View {
        VStack(alignment: .leading, spacing: 10) {
            OnboardingCallout(text: "Sun · 7 h today")
            OnboardingCallout(text: "27°C · humid")
                .padding(.leading, 36)
            OnboardingCallout(text: "Rain tomorrow")
                .padding(.leading, 12)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityHidden(true)
    }

    private var bottomCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("GROW WHERE YOU ARE")
                .font(PlantPotChrome.caption(11))
                .foregroundColor(PlantPotChrome.muted)
                .tracking(1.1)
            Text("Let's check your sky")
                .font(PlantPotChrome.title(28))
                .foregroundColor(PlantPotChrome.ink)
            Text(
                "Your local sun, rain and temperature help us time watering, "
                    + "warn about heatwaves and suggest plants that suit your climate."
            )
            .font(PlantPotChrome.body(15))
            .foregroundColor(PlantPotChrome.muted)

            HStack(alignment: .top, spacing: 10) {
                Text("We only use your approximate area and never share it.")
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(PlantPotChrome.ink)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(PlantPotChrome.needsCare.opacity(0.22))
            )

            if let error = store.locationService.errorMessage {
                Text(error)
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(PlantPotChrome.forest)
            }

            PlantPotPrimaryButton(
                title: isWorking ? "Finding you…" : "Allow location",
                enabled: isWorking == false,
                action: allowLocation
            )
            PlantPotSecondaryButton(title: "Enter my city") {
                showManual = true
            }
            Button("Do it later") {
                Haptics.tap()
                model.step = .proceed
            }
            .font(PlantPotChrome.heading(14))
            .foregroundColor(PlantPotChrome.muted)
            .frame(maxWidth: .infinity)
            .padding(.top, 2)
        }
        .padding(22)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(PlantPotChrome.card.opacity(0.97))
                .ignoresSafeArea(edges: .bottom)
        )
        .padding(.horizontal, 12)
        .padding(.bottom, 8)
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

#Preview {
    LocationPermissionView(store: .preview, model: OnboardingViewModel())
}
