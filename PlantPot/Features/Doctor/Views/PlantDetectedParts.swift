import SwiftUI
import UIKit

struct PlantDetectedIdentityCard: View {
    var draft: DetectedDraft
    @State private var decodedImage: UIImage?

    var body: some View {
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
        .plantDetectedCard()
        .onAppear {
            if decodedImage == nil, let data = draft.photo {
                decodedImage = UIImage(data: data)
            }
        }
        .onChange(of: draft.photo) { _, newData in
            decodedImage = newData.flatMap { UIImage(data: $0) }
        }
    }

    private var photoThumb: some View {
        Group {
            if let image = decodedImage {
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

    private var nameLine: String {
        CareGardenPlantMatcher.displayName(from: draft.plantName) == "this plant"
            ? "Not sure yet"
            : CareGardenPlantMatcher.displayName(from: draft.plantName)
    }

    private var confidenceLine: String {
        let percent = Int((min(max(draft.confidence, 0), 1) * 100).rounded())
        return percent > 0 ? "\(percent)% match" : "Take a clearer leaf photo"
    }
}

/// Shown when the online ID is not sure enough to name the plant on its own.
struct PlantCandidatePicker: View {
    var candidates: [IdentifyHit]
    var onPick: (IdentifyHit?) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Which plant is this?")
                .font(PlantPotChrome.heading(18))
                .foregroundColor(PlantPotChrome.ink)
            ForEach(candidates, id: \.self) { hit in
                Button { pick(hit) } label: { row(hit) }
                    .buttonStyle(.plain)
            }
            Button("None of these") { pick(nil) }
                .font(PlantPotChrome.caption(13))
                .foregroundColor(PlantPotChrome.forest)
        }
        .padding(14)
        .plantDetectedCard()
    }

    private func row(_ hit: IdentifyHit) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(hit.commonName.prefix(1).uppercased() + hit.commonName.dropFirst())
                    .font(PlantPotChrome.heading(15))
                    .foregroundColor(PlantPotChrome.ink)
            }
            Spacer()
            Text("\(Int((min(max(hit.confidence, 0), 1) * 100).rounded()))%")
                .font(PlantPotChrome.caption(12))
                .foregroundColor(PlantPotChrome.forest)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(PlantPotChrome.cream))
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private func pick(_ hit: IdentifyHit?) {
        Haptics.tap()
        onPick(hit)
    }
}

/// "Could be…" rows for the picked symptoms, taken from the disease guide data.
struct PlantDetectedSuggestions: View {
    var suggestions: [DiseaseGuide]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Could be")
                .font(PlantPotChrome.heading(16))
                .foregroundColor(PlantPotChrome.ink)
            ForEach(suggestions, id: \.name) { guide in
                VStack(alignment: .leading, spacing: 3) {
                    Text(guide.name)
                        .font(PlantPotChrome.heading(14))
                        .foregroundColor(PlantPotChrome.forest)
                    Text(guide.sign)
                        .font(PlantPotChrome.caption(12))
                        .foregroundColor(PlantPotChrome.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
            }
        }
        .padding(14)
        .plantDetectedCard()
    }
}

struct PlantDetectedSymptomGrid: View {
    let symptoms: [String]
    @Binding var selectedSymptoms: Set<String>
    var onChange: () -> Void

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
            ForEach(symptoms, id: \.self) { symptom in
                symptomButton(symptom)
            }
        }
    }

    private func symptomButton(_ symptom: String) -> some View {
        let selected = selectedSymptoms.contains(symptom)
        return Button {
            withAnimation(.easeInOut(duration: 0.25)) {
                if selected {
                    selectedSymptoms.remove(symptom)
                } else {
                    selectedSymptoms.insert(symptom)
                }
                onChange()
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

struct PlantDetectedNotesField: View {
    @Binding var notes: String
    var isRecording: Bool
    var voiceHint: String?
    var onNotesChange: () -> Void
    var onVoiceNote: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            notesEditor
            HStack {
                if let voiceHint, voiceHint.isEmpty == false {
                    Text(voiceHint)
                        .font(PlantPotChrome.caption(11))
                        .foregroundColor(PlantPotChrome.muted)
                }
                Spacer()
                voiceButton
            }
        }
    }

    private var notesEditor: some View {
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
                .onChange(of: notes) { _, _ in onNotesChange() }
        }
        .padding(14)
        .frame(minHeight: 96, alignment: .topLeading)
        .plantDetectedCard()
    }

    private var voiceButton: some View {
        Button(action: onVoiceNote) {
            Label(
                isRecording ? "Tap to stop" : "Voice note",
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

private struct PlantDetectedCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(PlantPotChrome.card.opacity(0.96))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
            )
    }
}

extension View {
    func plantDetectedCard() -> some View {
        modifier(PlantDetectedCardModifier())
    }
}

// MARK: - Previews
#Preview("Plant detected parts") {
    struct Host: View {
        @State private var selected: Set<String> = ["Brown spots"]
        @State private var notes = "Dark patches since the rain."
        var body: some View {
            ScrollView {
                VStack(spacing: 16) {
                    PlantDetectedIdentityCard(draft: .preview)
                    PlantDetectedSymptomGrid(
                        symptoms: ["Brown spots", "Yellow leaves", "Wilting"],
                        selectedSymptoms: $selected,
                        onChange: {}
                    )
                    PlantDetectedNotesField(
                        notes: $notes,
                        isRecording: false,
                        voiceHint: nil,
                        onNotesChange: {},
                        onVoiceNote: {}
                    )
                }
                .padding()
            }
            .background(PlantPotChrome.cream)
        }
    }
    return Host()
}
