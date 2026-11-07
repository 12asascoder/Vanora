import SwiftUI

struct OnboardingFlowView: View {
    @Bindable var store: AppStore
    @State private var model = OnboardingViewModel()
    @StateObject private var gardenStore = GardenStore()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var moment: GardenCameraMoment {
        GardenCameraMoment.moment(for: model.step, featurePage: model.featurePage)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                GardenStageBackground(
                    store: gardenStore,
                    moment: moment,
                    allowsInteraction: false,
                    washOpacity: model.step == .location ? 0.22 : 0.38
                )

                stepView
                    .transition(panelTransition)
            }
            .sproutHideNavBar()
            .sproutInteractivePop()
            .animation(
                reduceMotion
                    ? .easeInOut(duration: 0.25)
                    : .spring(response: 0.45, dampingFraction: 0.7),
                value: model.step
            )
            .animation(
                reduceMotion
                    ? .easeInOut(duration: 0.25)
                    : .spring(response: 0.4, dampingFraction: 0.7),
                value: model.featurePage
            )
        }
    }

    private var panelTransition: AnyTransition {
        if reduceMotion {
            return .opacity
        }
        return .asymmetric(
            insertion: .scale(scale: 0.8).combined(with: .opacity),
            removal: .opacity
        )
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
