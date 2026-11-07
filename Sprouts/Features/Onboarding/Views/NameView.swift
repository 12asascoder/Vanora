import SwiftUI

struct NameView: View {
    @Bindable var store: AppStore
    @Bindable var model: OnboardingViewModel
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: SproutTheme.Space.medium) {
                    OnboardingMascot(size: 112)
                        .padding(.top, 36)
                    Text("How do we call you?")
                        .font(GardenType.serifTitle(28))
                        .foregroundColor(Palette.ink)
                    Text("We will personalize your daily plant care routines and reminders.")
                        .font(GardenType.roundedBody(15))
                        .foregroundColor(Palette.ink.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 12)
                    nameCard
                        .padding(.top, SproutTheme.Space.small)
                }
                .padding(.horizontal, SproutTheme.Space.screen)
            }
            .scrollDismissesKeyboard(.interactively)
            GardenTerracottaButton(
                title: "Continue",
                enabled: model.canContinueName,
                action: continueOnboarding
            )
            .padding(.horizontal, SproutTheme.Space.screen)
            .padding(.bottom, 28)
        }
        .onAppear { focused = true }
    }

    private var nameCard: some View {
        GardenPanel(cornerRadius: 16) {
            VStack(spacing: SproutTheme.Space.medium) {
                Text("YOUR NAME")
                    .font(GardenType.roundedCaption(11))
                    .foregroundColor(Palette.ink.opacity(0.5))
                    .tracking(1.4)
                TextField("Enter your name", text: $model.name)
                    .font(GardenType.roundedBody(15))
                    .foregroundColor(Palette.ink)
                    .textInputAutocapitalization(.words)
                    .submitLabel(.continue)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(Palette.cream.darker(0.04))
                    .clipShape(Capsule())
                    .overlay {
                        Capsule()
                            .stroke(Palette.terracotta, lineWidth: 1.5)
                    }
                    .focused($focused)
                    .onSubmit(continueOnboarding)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 22)
        }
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
