import SwiftUI

struct OnboardingFlowView: View {
    @Bindable var store: AppStore
    @State private var model = OnboardingViewModel()

    var body: some View {
        NavigationStack {
            stepView
                .sproutScreen()
                .sproutHideNavBar()
                .sproutInteractivePop()
                .animation(.spring(duration: 0.35), value: model.step)
        }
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
