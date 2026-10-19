import SwiftUI

struct PlantDetectedView: View {
    @Environment(\.colorScheme) private var scheme
    var draft: DetectedDraft
    var onChange: (DetectedDraft) -> Void
    var onAnalyse: () -> Void
    var onBack: () -> Void

    @State private var notes: String
    @State private var roomID: UUID?
    @State private var voiceMessage = ""

    init(
        draft: DetectedDraft,
        onChange: @escaping (DetectedDraft) -> Void,
        onAnalyse: @escaping () -> Void,
        onBack: @escaping () -> Void
    ) {
        self.draft = draft
        self.onChange = onChange
        self.onAnalyse = onAnalyse
        self.onBack = onBack
        _notes = State(initialValue: draft.notes)
        _roomID = State(initialValue: draft.selectedRoomID)
    }

    var body: some View {
        SproutScreen {
            VStack(alignment: .leading, spacing: 16) {
                SproutTopBar(title: "Plant Diagnosis", backTitle: "Back to home", onBack: goBack)
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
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
                            roomMenu
                            notesBox
                            voiceButton
                        }
                    }
                }
                Button(action: analyse) {
                    Text("Analyse Plant")
                }
                .buttonStyle(SproutButtonStyle())
                .disabled(draft.isLoading)
            }
            .padding(Theme.pad)
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var photoCard: some View {
        ZStack(alignment: .bottomLeading) {
            photo
            HStack {
                Label("Photo ready", systemImage: "checkmark.circle.fill")
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .foregroundStyle(Theme.primary)
                    .background(.white, in: Capsule())
                Spacer()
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
        draft.plantName.isEmpty || draft.confidence < Theme.confidenceThreshold
    }

    private var nameLine: String {
        if unsure {
            return "Not sure yet"
        }
        return draft.plantName
    }

    private var confidenceLine: String {
        if unsure {
            return "Take a clearer photo of one affected leaf."
        }
        let percent = Int((draft.confidence * 100).rounded())
        return "\(percent)% match"
    }

    private var roomMenu: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Link to My Garden")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.muted(scheme))
            if draft.rooms.isEmpty {
                gardenRow("No garden plants yet")
            } else {
                Picker("Room", selection: $roomID) {
                    Text("Choose a plant").tag(UUID?.none)
                    ForEach(draft.rooms) { plant in
                        Text("\(plant.name) \(plant.room)").tag(UUID?.some(plant.id))
                    }
                }
                .pickerStyle(.menu)
                .padding(.horizontal, 8)
                .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
                .background(Theme.card(scheme), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                .shadow(color: .black.opacity(0.04), radius: 8, y: 3)
                .accessibilityLabel("Garden plant")
            }
        }
        .onChange(of: roomID) { _, _ in
            pushChange()
        }
    }

    private var notesBox: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("What have you noticed?")
                .font(.headline)
                .foregroundStyle(Theme.ink(scheme))
            TextField("Notes", text: $notes, axis: .vertical)
                .lineLimit(4...6)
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
                    Label("Voice Note", systemImage: "mic.fill")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Theme.primary)
                        .padding(.horizontal, 12)
                        .frame(minHeight: 36)
                        .background(Theme.chip, in: Capsule())
                }
                .accessibilityHint("Type the note if the microphone is unavailable")
            }
            if voiceMessage.isEmpty == false {
                Text(voiceMessage)
                    .font(.footnote)
                    .foregroundStyle(Theme.muted(scheme))
            }
        }
    }

    private func gardenRow(_ title: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "leaf.fill")
                .foregroundStyle(Theme.primary)
                .frame(width: 36, height: 36)
                .background(Theme.chip, in: Circle())
            Text(title)
                .foregroundStyle(Theme.ink(scheme))
            Spacer()
        }
        .padding(10)
        .background(Theme.card(scheme), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private func goBack() {
        Haptics.tap()
        onBack()
    }

    private func analyse() {
        Haptics.tap()
        pushChange()
        onAnalyse()
    }

    private func voice() {
        Haptics.tap()
        voiceMessage = "Type what you noticed. Voice notes are not saved yet."
    }

    private func pushChange() {
        var copy = draft
        copy.notes = notes
        copy.selectedRoomID = roomID
        onChange(copy)
    }
}

#if DEBUG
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
        onChange: { _ in },
        onAnalyse: {},
        onBack: {}
    )
}

#Preview("Detected loading") {
    PlantDetectedView(
        draft: DetectedDraft(
            photo: nil,
            plantName: "",
            confidence: 0,
            rooms: [],
            selectedRoomID: nil,
            notes: "",
            isLoading: true,
            errorMessage: nil
        ),
        onChange: { _ in },
        onAnalyse: {},
        onBack: {}
    )
}

#Preview("Detected error") {
    PlantDetectedView(
        draft: DetectedDraft(
            photo: nil,
            plantName: "",
            confidence: 0,
            rooms: [],
            selectedRoomID: nil,
            notes: "",
            isLoading: false,
            errorMessage: "The photo could not be read."
        ),
        onChange: { _ in },
        onAnalyse: {},
        onBack: {}
    )
}
#endif
