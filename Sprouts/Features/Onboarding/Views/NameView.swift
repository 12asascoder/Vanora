import SwiftUI

struct NameView: View {
    @Bindable var store: AppStore
    @Bindable var model: OnboardingViewModel
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: SproutTheme.Space.medium) {
                    OnboardingMascot(size: 120)
                        .padding(.top, 36)
                    Text("How do we call you?")
                        .font(SproutTheme.Typeface.title())
                        .foregroundStyle(SproutTheme.textPrimary)
                    Text("We will personalize your daily plant care routines and reminders.")
                        .font(SproutTheme.Typeface.body())
                        .foregroundStyle(SproutTheme.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 12)
                    nameCard
                        .padding(.top, SproutTheme.Space.small)
                }
                .padding(.horizontal, SproutTheme.Space.screen)
            }
            .scrollDismissesKeyboard(.interactively)
            SproutPrimaryButton(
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
        VStack(spacing: SproutTheme.Space.medium) {
            Text("YOUR NAME")
                .font(SproutTheme.Typeface.captionBold())
                .foregroundStyle(SproutTheme.textTertiary)
                .tracking(1.4)
            TextField("Enter your name", text: $model.name)
                .font(SproutTheme.Typeface.body())
                .foregroundStyle(SproutTheme.textPrimary)
                .textInputAutocapitalization(.words)
                .submitLabel(.continue)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(SproutTheme.card)
                .clipShape(Capsule())
                .overlay {
                    Capsule()
                        .stroke(SproutTheme.primary, lineWidth: 1.5)
                }
                .focused($focused)
                .onSubmit(continueOnboarding)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 22)
        .background(SproutTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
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
        .sproutScreen()
}
