import SwiftUI

struct GrowLocationView: View {
    @Bindable var store: AppStore
    @Bindable var model: OnboardingViewModel

    private let columns = [
        GridItem(.flexible(), spacing: SproutTheme.Space.compact),
        GridItem(.flexible(), spacing: SproutTheme.Space.compact)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: SproutTheme.Space.medium) {
            OnboardingHeader(title: "Where will you grow plants?") {
                model.step = .proceed
            }
            LazyVGrid(columns: columns, spacing: SproutTheme.Space.compact) {
                ForEach(GrowSpace.allCases) { space in
                    spaceCard(space)
                }
            }
            .padding(.horizontal, SproutTheme.Space.screen)
            weatherCard
            tipCard
            Spacer()
            SproutPrimaryButton(
                title: "Continue",
                enabled: model.canContinueSpaces
            ) {
                store.selectedSpaces = model.spaces
                store.persistAll()
                model.step = .purpose
            }
            .padding(.horizontal, SproutTheme.Space.screen)
            .padding(.bottom, 28)
        }
        .task {
            if let place = store.locationService.place, store.locationService.weather == nil {
                await store.locationService.apply(place)
            }
        }
    }

    private func spaceCard(_ space: GrowSpace) -> some View {
        let selected = model.spaces.contains(space)
        return Button(action: {
            Haptics.selection()
            model.toggleSpace(space)
        }, label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top) {
                    Text(space.title)
                        .font(SproutTheme.Typeface.heading())
                        .foregroundStyle(SproutTheme.textPrimary)
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: 8)
                    addMark(selected: selected)
                }
                Text(space.subtitle)
                    .font(SproutTheme.Typeface.caption())
                    .foregroundStyle(SproutTheme.textSecondary)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 132, alignment: .topLeading)
            .background(SproutTheme.spaceCard)
            .clipShape(RoundedRectangle(cornerRadius: SproutTheme.Radius.card, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: SproutTheme.Radius.card, style: .continuous)
                    .stroke(selected ? SproutTheme.stroke : Color.clear, lineWidth: 2)
            }
        })
        .buttonStyle(.plain)
    }

    private func addMark(selected: Bool) -> some View {
        Image(systemName: selected ? "checkmark" : "plus")
            .font(.system(size: 12, weight: .bold))
            .foregroundStyle(.white)
            .frame(width: 26, height: 26)
            .background(SproutTheme.primary)
            .clipShape(Circle())
    }

    private var tipCard: some View {
        HStack(alignment: .top, spacing: SproutTheme.Space.compact) {
            Image(systemName: "sun.max.fill")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(SproutTheme.primary)
                .frame(width: 36, height: 36)
                .background(SproutTheme.locationRing)
                .clipShape(Circle())
            Text(tipCopy)
                .font(SproutTheme.Typeface.caption())
                .foregroundStyle(SproutTheme.primary)
        }
        .padding(14)
        .background(SproutTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .padding(.horizontal, SproutTheme.Space.screen)
    }

    private var weatherCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Local conditions now")
                .font(SproutTheme.Typeface.captionBold())
                .foregroundStyle(SproutTheme.primary)
            Text(
                PlaceInsights.growDetail(
                    place: store.locationService.place,
                    weather: store.locationService.weather
                )
            )
            .font(SproutTheme.Typeface.caption())
            .foregroundStyle(SproutTheme.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(SproutTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .padding(.horizontal, SproutTheme.Space.screen)
    }

    private var tipCopy: AttributedString {
        PlaceInsights.growTip(
            place: store.locationService.place,
            weather: store.locationService.weather,
            spaces: model.spaces
        )
    }
}

#Preview {
    GrowLocationView(store: .preview, model: OnboardingViewModel())
        .sproutScreen()
}
