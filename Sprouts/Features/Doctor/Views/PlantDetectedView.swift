import SwiftUI

struct PlantDetectedView: View {
    @Environment(\.colorScheme) private var scheme
    var draft: DetectedDraft
    var actions: PlantDetectedActions
    var isRecording: Bool = false
    var voiceHint: String?

    @FocusState private var notesFocused: Bool
    @State private var notes: String
    @State private var voiceMessage = ""
    @State private var keyboardVisible = false
    @State private var showAddAlert = false
    @State private var didAskToAdd = false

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
    }

    var body: some View {
        SproutPinnedChrome {
            SproutTopBar(
                title: "Plant Diagnosis",
                backTitle: "Back to home",
                onBack: goBack,
                showsDone: keyboardVisible,
                onDone: { notesFocused = false }
            )
        } content: {
            if draft.isLoading {
                ProgressView("Reading the photo")
                    .frame(maxWidth: .infinity, minHeight: 180)
            } else if let message = draft.errorMessage {
                SproutStateMessage(
                    title: "Photo not ready",
                    message: message,
                    retryTitle: nil,
                    onRetry: nil
                )
            } else {
                photoCard
                GardenLinkCard(
                    link: draft.gardenLink,
                    plants: draft.rooms,
                    onAdd: actions.onAddToGarden,
                    onSkip: actions.onSkipGardenAdd,
                    onSelect: selectPlant
                )
                notesBox
                voiceButton
            }
        } footer: {
            Button(action: analyse) {
                Text("Analyse Plant")
            }
            .buttonStyle(SproutButtonStyle())
            .disabled(draft.isLoading)
        }
        .onKeyboardVisible($keyboardVisible)
        .onChange(of: draft.notes) { _, newValue in
            if newValue != notes {
                notes = newValue
            }
        }
        .onAppear(perform: offerAddIfNeeded)
        .onChange(of: draft.gardenLink) { _, _ in
            offerAddIfNeeded()
        }
        .alert("Add to My Garden?", isPresented: $showAddAlert) {
            Button("Add to Garden") {
                actions.onAddToGarden()
            }
            Button("Not now", role: .cancel) {
                actions.onSkipGardenAdd()
            }
        } message: {
            Text(addAlertMessage)
        }
    }

    private var photoCard: some View {
        ZStack(alignment: .bottomLeading) {
            photo
            HStack(spacing: 8) {
                Label(nameLine, systemImage: unsure ? "camera.fill" : "leaf.fill")
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .foregroundStyle(Theme.primary)
                    .background(.white, in: Capsule())
                Spacer()
                if unsure == false {
                    Text(confidenceLine)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(.black.opacity(0.45), in: Capsule())
                }
            }
            .padding(12)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 210)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Theme.primary.opacity(0.35), style: StrokeStyle(lineWidth: 1.4, dash: [7, 5]))
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(nameLine). \(confidenceLine)")
    }

    @ViewBuilder
    private var photo: some View {
        if let data = draft.photo, let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityLabel("Plant photo")
        } else {
            Theme.chip
                .overlay {
                    Image(systemName: "leaf.fill")
                        .font(.largeTitle)
                        .foregroundStyle(Theme.primary)
                }
                .accessibilityLabel("No photo yet")
        }
    }

    private var unsure: Bool {
        GardenPlantMatcher.displayName(from: draft.plantName) == "this plant"
    }

    private var nameLine: String {
        if unsure {
            return "Not sure yet"
        }
        return GardenPlantMatcher.displayName(from: draft.plantName)
    }

    private var confidenceLine: String {
        if unsure {
            return "Take a clearer photo of one affected leaf."
        }
        let percent = Int((draft.confidence * 100).rounded())
        return "\(percent)% match"
    }

    private var addAlertMessage: String {
        if case .suggestAdd(let name) = draft.gardenLink, name != "this plant" {
            return "\(name) isn’t in your garden yet. Add it so we can track this plant’s recovery?"
        }
        return "This plant isn’t in your garden yet. Add it so we can track its recovery?"
    }

    private var notesBox: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("What have you noticed?")
                .font(.headline)
                .foregroundStyle(Theme.ink(scheme))
            TextField("Notes", text: $notes, axis: .vertical)
                .lineLimit(4...6)
                .focused($notesFocused)
                .submitLabel(.done)
                .padding(16)
                .frame(minHeight: 120, alignment: .top)
                .background(Theme.card(scheme), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                .shadow(color: .black.opacity(0.04), radius: 8, y: 3)
                .onChange(of: notes) { _, _ in
                    pushChange()
                }
        }
    }

    private var voiceButton: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Be as detailed as possible")
                    .font(.caption)
                    .foregroundStyle(Theme.muted(scheme))
                Spacer()
                Button(action: voice) {
                    Label(isRecording ? "Listening…" : "Voice Note", systemImage: "mic.fill")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Theme.primary)
                        .padding(.horizontal, 12)
                        .frame(minHeight: 36)
                        .background(Theme.chip, in: Capsule())
                }
                .accessibilityHint("Type the note if the microphone is unavailable")
            }
            if let voiceHint, voiceHint.isEmpty == false {
                Text(voiceHint)
                    .font(.footnote)
                    .foregroundStyle(Theme.muted(scheme))
            } else if voiceMessage.isEmpty == false {
                Text(voiceMessage)
                    .font(.footnote)
                    .foregroundStyle(Theme.muted(scheme))
            }
        }
    }

    private func goBack() {
        Haptics.tap()
        notesFocused = false
        SproutKeyboard.dismiss()
        actions.onBack()
    }

    private func analyse() {
        Haptics.tap()
        notesFocused = false
        SproutKeyboard.dismiss()
        pushChange()
        actions.onAnalyse()
    }

    private func voice() {
        Haptics.tap()
        notesFocused = false
        SproutKeyboard.dismiss()
        if let onVoiceNote = actions.onVoiceNote {
            onVoiceNote()
        } else {
            voiceMessage = "Type what you noticed. Voice notes are not saved yet."
        }
    }

    private func pushChange() {
        var copy = draft
        copy.notes = notes
        actions.onChange(copy)
    }

    private func selectPlant(_ id: UUID) {
        var copy = draft
        copy.notes = notes
        copy.selectedRoomID = id
        actions.onChange(copy)
    }

    private func offerAddIfNeeded() {
        guard didAskToAdd == false else {
            return
        }
        guard draft.rooms.isEmpty else {
            return
        }
        if case .suggestAdd = draft.gardenLink {
            didAskToAdd = true
            showAddAlert = true
            actions.onGardenPromptShown()
        }
    }
}

#Preview("Detected empty") {
    PlantDetectedView(
        draft: DetectedDraft(
            photo: nil,
            plantName: "",
            confidence: 0,
            rooms: [],
            selectedRoomID: nil,
            notes: "",
            isLoading: false,
            errorMessage: nil
        ),
        actions: PlantDetectedActions(
            onChange: { _ in },
            onAnalyse: {},
            onBack: {},
            onVoiceNote: nil,
            onAddToGarden: {},
            onSkipGardenAdd: {}
        )
    )
}
