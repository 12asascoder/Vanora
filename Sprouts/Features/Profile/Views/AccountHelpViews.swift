import SwiftUI

struct AccountPrivacyView: View {
    @Bindable var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SproutScreenHeader(title: "Account & privacy") { dismiss() }

            infoRow(
                title: store.session.isSignedIn ? "Signed in with Apple" : "Skipped for now",
                detail: store.session.email.isEmpty ? "Garden stays on this iPhone" : store.session.email
            )

            linkRow("Garden backup", "icloud") {
                // Local-only backup reminder — persistence already runs via store.persistAll()
                store.persistAll()
                Haptics.success()
            }
            linkRow("Privacy policy", "doc.text") { openURL(SproutConstants.privacyURL) }
            linkRow("Terms of use", "doc.plaintext") { openURL(SproutConstants.termsURL) }

            Spacer()

            if store.session.isSignedIn {
                Button("Sign out") {
                    Task { await store.supabase.signOut() }
                    store.session.isSignedIn = false
                    store.persistAll()
                    dismiss()
                }
                .font(PlantPotChrome.heading(15))
                .foregroundColor(PlantPotChrome.forest)
                .frame(maxWidth: .infinity)
            }

            Button("Delete my garden data") {
                store.plants.removeAll()
                store.batches.removeAll()
                store.session.hasCompletedOnboarding = false
                store.persistAll()
                dismiss()
            }
            .font(PlantPotChrome.heading(15))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Capsule().fill(SproutTheme.danger))
            .padding(.horizontal, SproutTheme.Space.screen)
            .padding(.bottom, 28)
        }
        .plantPotStageScreen()
        .sproutHideNavBar()
        .sproutInteractivePop()
    }

    private func infoRow(title: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(PlantPotChrome.heading(16))
                .foregroundColor(PlantPotChrome.ink)
            Text(detail)
                .font(PlantPotChrome.caption(12))
                .foregroundColor(PlantPotChrome.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(cardFill)
        .overlay(cardStroke)
        .padding(.horizontal, SproutTheme.Space.screen)
    }

    private func linkRow(_ title: String, _ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Image(systemName: symbol)
                    .foregroundColor(PlantPotChrome.forest)
                Text(title)
                    .font(PlantPotChrome.heading(16))
                    .foregroundColor(PlantPotChrome.ink)
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(PlantPotChrome.muted)
            }
            .padding(14)
            .background(cardFill)
            .overlay(cardStroke)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, SproutTheme.Space.screen)
    }

    private var cardFill: some View {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
            .fill(PlantPotChrome.card.opacity(0.96))
    }

    private var cardStroke: some View {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
            .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
    }
}

struct HelpFeedbackView: View {
    @Bindable var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var message = ""
    @State private var sent = false
    @State private var expandedFAQ: String?

    private let faqs: [(String, String)] = [
        (
            "Why is my plant drooping?",
            "Check soil moisture and light first. Soft stems usually mean too much water; "
                + "crispy edges often mean thirst or harsh sun."
        ),
        (
            "How often should I fertilise?",
            "Most houseplants like a light organic feed every 2–4 weeks in growing season."
        ),
        (
            "When do I move a plant?",
            "Only when another saved space is clearly kinder for a few weeks — "
                + "we will nudge you when that happens."
        )
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SproutScreenHeader(title: "Help & feedback") { dismiss() }

                ForEach(faqs, id: \.0) { item in
                    faqRow(item.0, item.1)
                }

                Text("Tell us anything")
                    .font(PlantPotChrome.heading(16))
                    .foregroundColor(PlantPotChrome.ink)
                    .padding(.horizontal, SproutTheme.Space.screen)

                TextEditor(text: $message)
                    .frame(height: 120)
                    .padding(8)
                    .scrollContentBackground(.hidden)
                    .background(cardFill)
                    .overlay(cardStroke)
                    .padding(.horizontal, SproutTheme.Space.screen)

                if sent {
                    Text("Thanks — we have your note.")
                        .font(PlantPotChrome.caption(12))
                        .foregroundColor(PlantPotChrome.forest)
                        .padding(.horizontal, SproutTheme.Space.screen)
                        .transition(.opacity)
                }

                SproutPrimaryButton(
                    title: "Send feedback",
                    enabled: message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
                ) {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        sent = true
                        message = ""
                    }
                    Haptics.success()
                }
                .padding(.horizontal, SproutTheme.Space.screen)

                Button("Visit help pages") { openURL(SproutConstants.helpURL) }
                    .font(PlantPotChrome.heading(15))
                    .foregroundColor(PlantPotChrome.forest)
                    .padding(.horizontal, SproutTheme.Space.screen)
                    .padding(.bottom, 28)
            }
        }
        .plantPotStageScreen()
        .sproutHideNavBar()
        .sproutInteractivePop()
    }

    private func faqRow(_ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Button {
                withAnimation(.easeInOut(duration: 0.25)) {
                    expandedFAQ = expandedFAQ == title ? nil : title
                }
            } label: {
                HStack {
                    Text(title)
                        .font(PlantPotChrome.heading(15))
                        .foregroundColor(PlantPotChrome.ink)
                        .multilineTextAlignment(.leading)
                    Spacer()
                    Image(systemName: expandedFAQ == title ? "chevron.up" : "chevron.down")
                        .foregroundColor(PlantPotChrome.muted)
                }
            }
            .buttonStyle(.plain)

            if expandedFAQ == title {
                Text(body)
                    .font(PlantPotChrome.body(14))
                    .foregroundColor(PlantPotChrome.muted)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(14)
        .background(cardFill)
        .overlay(cardStroke)
        .padding(.horizontal, SproutTheme.Space.screen)
    }

    private var cardFill: some View {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
            .fill(PlantPotChrome.card.opacity(0.96))
    }

    private var cardStroke: some View {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
            .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
    }
}

#Preview {
    HelpFeedbackView(store: .preview)
        .environmentObject(GardenStore())
}
