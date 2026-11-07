import SwiftUI

struct AccountPrivacyView: View {
    @Bindable var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: SproutTheme.Space.medium) {
            SproutScreenHeader(title: "Account & privacy") { dismiss() }
            info("Signed in", store.session.isSignedIn ? "Apple ID" : "Skipped for now")
            info("Email", store.session.email.isEmpty ? "Not shared" : store.session.email)
            Button("Open privacy policy") { openURL(SproutConstants.privacyURL) }
                .font(SproutTheme.Typeface.bodyBold())
                .foregroundStyle(SproutTheme.primary)
                .padding(.horizontal, SproutTheme.Space.screen)
            Button("Open terms") { openURL(SproutConstants.termsURL) }
                .font(SproutTheme.Typeface.bodyBold())
                .foregroundStyle(SproutTheme.primary)
                .padding(.horizontal, SproutTheme.Space.screen)
            Spacer()
            if store.session.isSignedIn {
                SproutPrimaryButton(title: "Sign out") {
                    Task { await store.supabase.signOut() }
                    store.session.isSignedIn = false
                    store.persistAll()
                    dismiss()
                }
                .padding(.horizontal, SproutTheme.Space.screen)
            }
            Button("Reset onboarding") {
                store.session.hasCompletedOnboarding = false
                store.persistAll()
            }
            .font(SproutTheme.Typeface.bodyBold())
            .foregroundStyle(SproutTheme.danger)
            .frame(maxWidth: .infinity)
            .padding(.bottom, 28)
        }
        .sproutScreen()
        .sproutHideNavBar()
        .sproutInteractivePop()
    }

    private func info(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .font(SproutTheme.Typeface.heading())
            Spacer()
            Text(value)
                .font(SproutTheme.Typeface.body())
                .foregroundStyle(SproutTheme.textSecondary)
        }
        .padding()
        .background(SproutTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: SproutTheme.Radius.card, style: .continuous))
        .padding(.horizontal, SproutTheme.Space.screen)
    }
}

struct HelpFeedbackView: View {
    @Bindable var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var message = ""
    @State private var sent = false

    var body: some View {
        VStack(alignment: .leading, spacing: SproutTheme.Space.medium) {
            SproutScreenHeader(title: "Help & feedback") { dismiss() }
            Text("Tell us how \(SproutConstants.appName) could care better.")
                .font(SproutTheme.Typeface.body())
                .foregroundStyle(SproutTheme.textSecondary)
                .padding(.horizontal, SproutTheme.Space.screen)
            TextEditor(text: $message)
                .frame(height: 140)
                .padding(8)
                .scrollContentBackground(.hidden)
                .background(SproutTheme.card)
                .clipShape(RoundedRectangle(cornerRadius: SproutTheme.Radius.card, style: .continuous))
                .padding(.horizontal, SproutTheme.Space.screen)
            if sent {
                Text("Thanks — we have your note.")
                    .font(SproutTheme.Typeface.caption())
                    .foregroundStyle(SproutTheme.primary)
                    .padding(.horizontal, SproutTheme.Space.screen)
            }
            SproutPrimaryButton(
                title: "Send feedback",
                enabled: message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
            ) {
                sent = true
                message = ""
                Haptics.success()
            }
            .padding(.horizontal, SproutTheme.Space.screen)
            Button("Visit help pages") { openURL(SproutConstants.helpURL) }
                .font(SproutTheme.Typeface.bodyBold())
                .foregroundStyle(SproutTheme.primary)
                .padding(.horizontal, SproutTheme.Space.screen)
            Spacer()
        }
        .sproutScreen()
        .sproutHideNavBar()
        .sproutInteractivePop()
    }
}

#Preview {
    HelpFeedbackView(store: .preview)
}
