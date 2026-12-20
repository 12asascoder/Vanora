
import SwiftUI

struct PlantDetectedView: View {

    var draft: DetectedDraft

    var actions: PlantDetectedActions

    var isRecording: Bool = false

    var voiceHint: String?

    @State private var notes: String

    @State private var selectedSymptoms: Set<String>
    @State private var typedName = ""
    @FocusState private var nameFocused: Bool
    @State private var showAddAlert = false

    @State private var didAskToAdd = false

    private let symptoms = SymptomDiagnosis.chips

    init(
        draft: DetectedDraft,
        actions: PlantDetectedActions,
        isRecording: Bool = false,
        voiceHint: String? = nil
    ) {
        self.draft = draft
        self.actions = actions
        self.isRecording = isRecording
        self.voiceHint = voiceHint

        _notes = State(initialValue: draft.notes)
        _selectedSymptoms = State(initialValue: draft.symptoms)
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    topBar
                    mainContent
                }
                .padding(20)
                .padding(.bottom, 100)
                .animation(.easeInOut(duration: 0.25), value: selectedSymptoms)
            }

            diagnoseButton
        }
        .background(PlantPotChrome.cream.ignoresSafeArea())
        .onAppear(perform: offerAddIfNeeded)
        .alert("Add to My Garden?", isPresented: $showAddAlert) {
            Button("Add to Garden") { actions.onAddToGarden() }
            Button("Not now", role: .cancel) { actions.onSkipGardenAdd() }
        } message: {
            Text("Track this plant’s recovery in your garden?")
        }
    }

    private var suggestions: [DiseaseGuide] {
        SymptomDiagnosis.suggestions(symptoms: selectedSymptoms, notes: notes)
    }

    private var trimmedName: String {
        typedName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// True while the plant has no name, or the name on the draft is the one the user typed.
    private var asksForName: Bool {
        draft.plantName.isEmpty || nameFocused || (trimmedName.isEmpty == false && draft.plantName == trimmedName)
    }

    private var hasName: Bool {
        draft.plantName.isEmpty == false
    }

    private var canDiagnose: Bool {
        hasName && (selectedSymptoms.isEmpty == false
            || notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false)
    }

    private var topBar: some View {
        HStack {
            PlantPotBackButton(action: goBack)

            Text("Plant identified")
                .font(PlantPotChrome.title(24))
                .foregroundColor(PlantPotChrome.ink)

            Spacer()
            if draft.isLoading == false, draft.errorMessage == nil, hasName, asksForName == false {
                identifiedBadge
            }
        }
    }

    private var identifiedBadge: some View {
        Label("Identified", systemImage: "checkmark")
            .font(PlantPotChrome.caption(11))
            .foregroundColor(PlantPotChrome.forest)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Capsule().fill(PlantPotChrome.sage.opacity(0.45)))
    }

    @ViewBuilder
    private var mainContent: some View {
        if draft.isLoading {
            ProgressView("Reading the photo")
                .tint(PlantPotChrome.forest)
                .frame(maxWidth: .infinity, minHeight: 180)

        } else if let message = draft.errorMessage {
            Text(message)
                .font(PlantPotChrome.body(15))
                .foregroundColor(PlantPotChrome.muted)

        } else {
            if draft.candidates.isEmpty == false {
                PlantCandidatePicker(
                    candidates: draft.candidates,
                    onPick: actions.onPickCandidate
                )
            }

            PlantDetectedIdentityCard(draft: draft)
            if asksForName {
                nameField
            }
            Text("What are you noticing?")
                .font(PlantPotChrome.heading(18))
                .foregroundColor(PlantPotChrome.ink)
            if draft.photoHints.isEmpty == false {
                Label("Some symptoms were picked from your photo. Untick any that are wrong.",
                      systemImage: "camera.viewfinder")
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(PlantPotChrome.muted)
            }
            PlantDetectedSymptomGrid(
                symptoms: symptoms,
                selectedSymptoms: $selectedSymptoms,
                onChange: pushChange
            )
            if suggestions.isEmpty == false {
                PlantDetectedSuggestions(suggestions: suggestions)
                    .transition(.opacity)
            }
            PlantDetectedNotesField(
                notes: $notes,
                isRecording: isRecording,
                voiceHint: voiceHint,
                onNotesChange: pushChange,
                onVoiceNote: voiceNote
            )
        }
    }

    private var nameField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("What’s this plant called?")
                .font(PlantPotChrome.heading(16))
                .foregroundColor(PlantPotChrome.ink)
            TextField("e.g. Monstera, or your own nickname", text: $typedName)
                .font(PlantPotChrome.body(15))
                .focused($nameFocused)
                .textInputAutocapitalization(.words)
                .submitLabel(.done)
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.white))
                .onChange(of: typedName) { _, _ in pushChange() }
        }
    }

    private var buttonTitle: String {
        if hasName == false {
            return "Tell us the plant’s name"
        }
        return canDiagnose ? "Diagnose my plant" : "Tell us what you’re noticing"
    }

    private var diagnoseButton: some View {
        Button(action: analyse) {
            Text(buttonTitle)
                .font(PlantPotChrome.heading(16))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    Capsule().fill(
                        draft.isLoading || canDiagnose == false
                            ? PlantPotChrome.forest.opacity(0.4)
                            : PlantPotChrome.forest
                    )
                )
        }
        .buttonStyle(.plain)
        .disabled(draft.isLoading || canDiagnose == false)
        .padding(.horizontal, 20)
        .padding(.bottom, 20)
        .background(PlantPotChrome.cream.ignoresSafeArea(edges: .bottom))
    }

    private func goBack() {
        Haptics.tap()
        actions.onBack()
    }

    private func analyse() {
        Haptics.tap()
        pushChange()
        actions.onAnalyse()
    }

    private func voiceNote() {
        Haptics.tap()

        actions.onVoiceNote? { text in
            let spoken = text.trimmingCharacters(in: .whitespacesAndNewlines)

            guard spoken.isEmpty == false else {
                return
            }

            let typed = notes.trimmingCharacters(in: .whitespacesAndNewlines)
            notes = typed.isEmpty ? spoken : typed + " " + spoken

            pushChange()
        }
    }

    private func pushChange() {
        var copy = draft
        copy.notes = notes
        if asksForName {
            copy.plantName = trimmedName
        }
        copy.symptoms = selectedSymptoms
        actions.onChange(copy)
    }

    private func offerAddIfNeeded() {
        guard didAskToAdd == false, draft.rooms.isEmpty else {
            return
        }

        if case .suggestAdd = draft.gardenLink {
            didAskToAdd = true
            showAddAlert = true
            actions.onGardenPromptShown()
        }
    }
}

// MARK: - Previews

#Preview("Plant detected") {
    PlantDetectedView(draft: .preview, actions: .preview)
}
