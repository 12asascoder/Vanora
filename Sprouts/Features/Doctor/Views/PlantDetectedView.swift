import SwiftUI
import UIKit

struct PlantDetectedView: View {
    var draft: DetectedDraft
    var actions: PlantDetectedActions
    var isRecording: Bool = false
    var voiceHint: String?

    @State private var notes: String
    @State private var selectedSymptoms: Set<String> = []
    @State private var showAddAlert = false
    @State private var didAskToAdd = false

    private let symptoms = [
        "Brown spots", "Yellow leaves", "Wilting",
        "Holes", "White powder", "Curling"
    ]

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
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        SproutBackButton(action: goBack)
                        Text("Plant identified")
                            .font(PlantPotChrome.title(24))
                            .foregroundColor(PlantPotChrome.ink)
                        Spacer()
                        if draft.isLoading == false, draft.errorMessage == nil {
                            identifiedBadge
                        }
                    }

                    if draft.isLoading {
                        ProgressView("Reading the photo")
                            .tint(PlantPotChrome.forest)
                            .frame(maxWidth: .infinity, minHeight: 180)
                    } else if let message = draft.errorMessage {
                        Text(message)
                            .font(PlantPotChrome.body(15))
                            .foregroundColor(PlantPotChrome.muted)
                    } else {
                        plantCard
                        Text("What are you noticing?")
                            .font(PlantPotChrome.heading(18))
                            .foregroundColor(PlantPotChrome.ink)
                        symptomGrid
                        notesField
                    }
                }
                .padding(20)
                .padding(.bottom, 100)
                .animation(.easeInOut(duration: 0.25), value: selectedSymptoms)
            }

            Button(action: analyse) {
                Text("Diagnose my plant")
                    .font(PlantPotChrome.heading(16))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        Capsule().fill(
                            draft.isLoading
                                ? PlantPotChrome.forest.opacity(0.4)
                                : PlantPotChrome.forest
                        )
                    )
            }
            .buttonStyle(.plain)
            .disabled(draft.isLoading)
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
            .background(PlantPotChrome.cream.ignoresSafeArea(edges: .bottom))
        }
        .background(PlantPotChrome.cream.ignoresSafeArea())
        .onAppear(perform: offerAddIfNeeded)
        .onChange(of: draft.notes) { _, value in
            if value != notes, isRecording || value.count > notes.count {
                notes = value
            }
        }
        .alert("Add to My Garden?", isPresented: $showAddAlert) {
            Button("Add to Garden") { actions.onAddToGarden() }
            Button("Not now", role: .cancel) { actions.onSkipGardenAdd() }
        } message: {
            Text("Track this plant’s recovery in your garden?")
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

    private var plantCard: some View {
        HStack(spacing: 14) {
            photoThumb
            VStack(alignment: .leading, spacing: 6) {
                Text(nameLine)
                    .font(PlantPotChrome.heading(18))
                    .foregroundColor(PlantPotChrome.ink)
                Text(confidenceLine)
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(PlantPotChrome.forest.opacity(0.85)))
            }
            Spacer()
        }
        .padding(14)
        .background(cardFill)
        .overlay(cardStroke)
    }

    private var photoThumb: some View {
        Group {
            if let data = draft.photo, let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                PlantPotChrome.sage.opacity(0.35)
                    .overlay {
                        Image(systemName: "leaf.fill")
                            .foregroundColor(PlantPotChrome.forest)
                    }
            }
        }
        .frame(width: 72, height: 72)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var symptomGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
            ForEach(symptoms, id: \.self) { symptom in
                let selected = selectedSymptoms.contains(symptom)
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        if selected {
                            selectedSymptoms.remove(symptom)
                        } else {
                            selectedSymptoms.insert(symptom)
                        }
                        pushChange()
                    }
                } label: {
                    Text(symptom)
                        .font(PlantPotChrome.caption(12))
                        .foregroundColor(selected ? .white : PlantPotChrome.ink)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(selected ? PlantPotChrome.forest : PlantPotChrome.card)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(
                                    PlantPotChrome.forest.opacity(selected ? 0 : 0.15),
                                    lineWidth: 1
                                )
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var notesField: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .topLeading) {
                if notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text("Dark patches on the lower leaves since the rain…")
                        .font(PlantPotChrome.body(15))
                        .foregroundColor(PlantPotChrome.muted.opacity(0.7))
                        .padding(.top, 8)
                        .padding(.leading, 4)
                        .allowsHitTesting(false)
                }
                TextField("", text: $notes, axis: .vertical)
                    .lineLimit(3...6)
                    .font(PlantPotChrome.body(15))
                    .foregroundColor(PlantPotChrome.ink)
                    .onChange(of: notes) { _, _ in pushChange() }
            }
            .padding(14)
            .frame(minHeight: 96, alignment: .topLeading)
            .background(cardFill)
            .overlay(cardStroke)

            HStack {
                if let voiceHint, voiceHint.isEmpty == false {
                    Text(voiceHint)
                        .font(PlantPotChrome.caption(11))
                        .foregroundColor(PlantPotChrome.muted)
                }
                Spacer()
                Button(action: voiceNote) {
                    Label(
                        isRecording ? "Listening…" : "Voice note",
                        systemImage: isRecording ? "waveform" : "mic.fill"
                    )
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(PlantPotChrome.forest)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        Capsule().fill(
                            isRecording
                                ? PlantPotChrome.sage.opacity(0.55)
                                : PlantPotChrome.sage.opacity(0.35)
                        )
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var nameLine: String {
        CareGardenPlantMatcher.displayName(from: draft.plantName) == "this plant"
            ? "Not sure yet"
            : CareGardenPlantMatcher.displayName(from: draft.plantName)
    }

    private var confidenceLine: String {
        let percent = Int((draft.confidence * 100).rounded())
        return percent > 0 ? "\(percent)% match" : "Take a clearer leaf photo"
    }

    private var cardFill: some View {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
            .fill(PlantPotChrome.card.opacity(0.96))
    }

    private var cardStroke: some View {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
            .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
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
        actions.onVoiceNote?()
    }

    private func pushChange() {
        var copy = draft
        let symptomText = selectedSymptoms.sorted().joined(separator: ", ")
        if symptomText.isEmpty {
            copy.notes = notes
        } else if notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            copy.notes = symptomText
        } else {
            copy.notes = symptomText + ". " + notes
        }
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
