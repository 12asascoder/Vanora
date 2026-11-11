import SwiftUI

struct AddPlantFlowView: View {
    @Bindable var store: AppStore
    @Binding var isPresented: Bool
    @State private var model = OnboardingViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                switch model.step {
                case .onboardChoice, .welcome, .name, .features, .location, .proceed, .purpose, .space, .recommended:
                    OnboardPlantView(model: model, store: store, onManual: {
                        model.identifiedPlant = nil
                        model.identifiedPhoto = nil
                        model.step = .find
                    }, onIdentified: { plant, image, percent in
                        model.identifiedPlant = plant
                        model.identifiedPhoto = image
                        model.matchPercent = percent
                        model.step = .identified
                    }, onClose: close)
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
                    FindPlantView(store: store, model: model, onClose: close)
                case .keep:
                    PlantKeepLocationView(store: store, model: model, onFinished: close)
                }
            }
            .plantPotStageScreen(washOpacity: 0.7)
            .sproutHideNavBar()
            .sproutInteractivePop()
        }
        .onAppear {
            model.step = .onboardChoice
        }
    }

    private func close() {
        isPresented = false
        dismiss()
    }
}

#Preview {
    AddPlantFlowView(store: .preview, isPresented: .constant(true))
}
