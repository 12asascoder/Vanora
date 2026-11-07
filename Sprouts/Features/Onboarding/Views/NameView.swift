import SwiftUI

struct NameView: View {
    @Bindable var store: AppStore
    @Bindable var model: OnboardingViewModel
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: 0) {
            OnboardingTopBar(
                step: .name,
                featurePage: model.featurePage,
                featureCount: model.features.count,
                onBack: { model.step = .welcome }
            )

            Spacer(minLength: 12)

            VStack(alignment: .leading, spacing: 14) {
                Text("What should we call you?")
                    .font(PlantPotChrome.title(30))
                    .foregroundColor(PlantPotChrome.ink)

                TextField("Your name", text: $model.name)
                    .font(PlantPotChrome.body(17))
                    .foregroundColor(PlantPotChrome.ink)
                    .textInputAutocapitalization(.words)
                    .submitLabel(.continue)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(PlantPotChrome.card.opacity(0.96))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(PlantPotChrome.forest.opacity(0.16), lineWidth: 1.2)
                    )
                    .focused($focused)
                    .onSubmit(continueOnboarding)
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(PlantPotChrome.card.opacity(0.94))
            )
            .padding(.horizontal, 20)

            Spacer()

            PlantPotPrimaryButton(
                title: "Continue",
                enabled: model.canContinueName,
                action: continueOnboarding
            )
            .padding(.horizontal, 20)
            .padding(.bottom, 28)
        }
        .onAppear { focused = true }
    }

    private func continueOnboarding() {
        guard model.canContinueName else { return }
        store.session.userName = model.trimmedName
        store.profile.name = model.trimmedName
        store.persistAll()
        model.step = .features
    }
}

#Preview {
    NameView(store: .preview, model: OnboardingViewModel())
}
