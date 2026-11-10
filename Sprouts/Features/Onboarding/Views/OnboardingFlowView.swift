import SwiftUI

struct OnboardingFlowView: View {
    @Bindable var store: AppStore
    @State private var model = OnboardingViewModel()
    @StateObject private var gardenStore = GardenStore()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var backgroundWash: Double {
        switch model.step {
        case .welcome, .features: 0.08
        case .name: 0.14
        case .location: 0.12
        case .proceed: 0.35
        default: 0.28
        }
    }

    /// Static framing only (no animated camera pans) — inspired by the mockup journey.
    private var moment: GardenCameraMoment {
        switch model.step {
        case .welcome: return .overview
        case .name: return .cottage
        case .features:
            switch model.featurePage {
            case 0: return .beds
            case 1: return .recovery
            default: return .overview
            }
        case .location: return .pond
        case .proceed: return .cottage
        default: return .overview
        }
    }

    /// Welcome keeps ambient garden motion; later onboarding steps stay still.
    private var welcomeAnimates: Bool {
        model.step == .welcome && reduceMotion == false
    }

    var body: some View {
        NavigationStack {
            ZStack {
                GardenStageBackground(
                    store: gardenStore,
                    moment: moment,
                    allowsInteraction: false,
                    isAnimated: welcomeAnimates,
                    washOpacity: backgroundWash
                )
                .ignoresSafeArea()
                .animation(nil, value: model.step)
                .animation(nil, value: model.featurePage)

                stepView
                    .id(model.step)
                    .transition(panelTransition)
                    .animation(
                        reduceMotion ? .easeOut(duration: 0.2) : .easeInOut(duration: 0.28),
                        value: model.step
                    )
                    .animation(
                        reduceMotion ? .easeOut(duration: 0.18) : .easeInOut(duration: 0.22),
                        value: model.featurePage
                    )
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .environment(\.gardenAnimates, welcomeAnimates)
            .environment(\.gardenAmbientPaused, welcomeAnimates == false)
            .sproutHideNavBar()
            .sproutInteractivePop()
        }
    }

    private var panelTransition: AnyTransition {
        .opacity
    }

    @ViewBuilder
    private var stepView: some View {
        switch model.step {
        case .welcome:
            WelcomeView(store: store, model: model)
        case .name:
            NameView(store: store, model: model)
        case .features:
            FeaturesCarouselView(model: model)
        case .location:
            LocationPermissionView(store: store, model: model)
        case .proceed:
            ProceedChoiceView(model: model)
        case .space:
            GrowLocationView(store: store, model: model)
        case .purpose:
            PurposeView(store: store, model: model)
        case .recommended:
            RecommendedPlantsView(store: store, model: model)
        case .onboardChoice:
            OnboardPlantView(model: model, store: store, onManual: {
                model.identifiedPlant = nil
                model.identifiedPhoto = nil
                model.step = .find
            }, onIdentified: { plant, image, percent in
                model.identifiedPlant = plant
                model.identifiedPhoto = image
                model.matchPercent = percent
                model.step = .identified
            })
        case .identified:
            IdentifiedPlantView(model: model, onNotThis: {
                model.identifiedPlant = nil
                model.identifiedPhoto = nil
                model.step = .find
            }, onAdd: {
                model.keepReturnStep = .identified
                model.step = .keep
            })
        case .find:
            FindPlantView(store: store, model: model)
        case .keep:
            PlantKeepLocationView(store: store, model: model)
        }
    }
}

#Preview {
    OnboardingFlowView(store: .preview)
}
