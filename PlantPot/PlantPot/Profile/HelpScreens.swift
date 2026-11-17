import SwiftUI

// MARK: - Help & feedback

/// Quick guides and a feedback box.
struct HelpView: View {
    @Binding var path: [ProfileRoute]

    @State private var feedback = ""
    @State private var didSend = false
    @State private var openGuide: HelpGuide?
    @State private var showPhotoCredits = false

    var body: some View {
        ProfilePage(title: "Help & feedback", path: $path) {
            ProfileCard {
                ForEach(Array(HelpGuide.allCases.enumerated()), id: \.element) { index, guide in
                    if index > 0 {
                        ProfileDivider()
                    }
                    ProfileRow(symbol: guide.symbol, title: guide.title, subtitle: "Quick guide · 2 min") {
                        openGuide = guide
                    }
                }
            }
            Text("Tell us anything")
                .gardenEyebrow()
                .padding(.top, 8)
            VStack(alignment: .leading, spacing: 10) {
                Text("How could Plant Pot care better?")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(GardenPalette.ink)
                TextEditor(text: $feedback)
                    .scrollContentBackground(.hidden)
                    .frame(height: 96)
                    .padding(8)
                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(GardenPalette.sunken))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(GardenPalette.borderStrong, lineWidth: 1)
                    )
                    .accessibilityLabel("Your feedback")
                if didSend {
                    SetupNotice(symbol: "checkmark", text: Text("Thank you! We read every message."), tone: .success)
                } else {
                    Button("Send feedback") {
                        withAnimation {
                            didSend = true
                            feedback = ""
                        }
                    }
                    .buttonStyle(SetupButtonStyle(kind: .secondary, height: 48))
                    .disabled(feedback.trimmingCharacters(in: .whitespacesAndNewlines).count < 3)
                }
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(GardenPalette.surface))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(GardenPalette.border, lineWidth: 1)
            )
            Text("Data sources")
                .gardenEyebrow()
                .padding(.top, 8)
            VStack(alignment: .leading, spacing: 8) {
                Text("Pl@ntNet — image identification (attribution required).")
                Text("Open-Meteo — weather data (CC BY 4.0).")
                Button("Wikimedia Commons — plant photos. See photo credits") {
                    showPhotoCredits = true
                }
                .foregroundStyle(GardenPalette.forest)
                Text("Plant Pot seed — offline household catalogue; confidence capped until gold-set verification.")
                Text("NASA Clean Air Study — air claims are modest and evidence-graded only.")
            }
            .font(.system(size: 13))
            .foregroundStyle(GardenPalette.inkSecondary)
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(GardenPalette.surface))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(GardenPalette.border, lineWidth: 1)
            )
        }
        .sheet(item: $openGuide) { guide in
            ReadingSheet(title: guide.title, paragraphs: guide.paragraphs)
        }
        .sheet(isPresented: $showPhotoCredits) {
            ReadingSheet(title: "Photo credits", paragraphs: PlantPhotoLibrary.creditLines)
        }
    }
}

/// Short built-in guides.
enum HelpGuide: String, CaseIterable, Identifiable {
    case drooping
    case recipes
    case doctor

    var id: String { rawValue }

    var title: String {
        switch self {
        case .drooping:
            return "Why is my plant drooping?"
        case .recipes:
            return "How do plant food recipes work?"
        case .doctor:
            return "How does the plant doctor decide?"
        }
    }

    var symbol: String {
        switch self {
        case .drooping:
            return "leaf"
        case .recipes:
            return "leaf.arrow.triangle.circlepath"
        case .doctor:
            return "heart.text.square"
        }
    }

    var paragraphs: [String] {
        switch self {
        case .drooping:
            return [
                "Most drooping comes from water: too little, or too much. Push a finger 2 cm into the soil.",
                "Dry soil means it’s thirsty. Water slowly at the base until it drains.",
                "Wet soil means the roots need air. Let it dry out and check the pot has drainage holes.",
                "Heat can also cause midday drooping that recovers by evening. Move it out of harsh afternoon sun."
            ]
        case .recipes:
            return [
                "Every recipe in Fertiliser has been tested with a fixed list of ingredients.",
                "We never mix random ingredients, because some combinations rot, smell or burn roots.",
                "Guided preparation walks you through each step, with what to do, what to avoid and why."
            ]
        case .doctor:
            return [
                "The plant doctor looks at your photo and what you describe, then compares it with known problems.",
                "It shows how confident it is and other possibilities, so you can judge for yourself.",
                "If a problem keeps spreading after a few days, show the plant to a local nursery."
            ]
        }
    }
}

// MARK: - Policies

/// The two policy pages.
enum PolicyPage: String, Identifiable {
    case privacy
    case terms

    var id: String { rawValue }

    var title: String { self == .privacy ? "Privacy policy" : "Terms of use" }

    var paragraphs: [String] {
        switch self {
        case .privacy:
            return [
                "Your garden is stored on this iPhone.",
                "We use your approximate location only to fetch local weather. It is never shared or sold.",
                "Photos you take to identify plants stay on your device.",
                "You can delete all of your garden data at any time from Account & privacy."
            ]
        case .terms:
            return [
                "Plant Pot offers care suggestions, not professional advice.",
                "Follow recipe safety notes, and keep homemade feeds away from children and pets.",
                "Be kind in feedback. We read every message."
            ]
        }
    }
}

struct PolicySheet: View {
    let page: PolicyPage

    var body: some View {
        ReadingSheet(title: page.title, paragraphs: page.paragraphs)
    }
}

/// A simple readable sheet with a title and paragraphs.
struct ReadingSheet: View {
    let title: String
    let paragraphs: [String]

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(paragraphs, id: \.self) { paragraph in
                        Text(paragraph)
                            .font(.system(size: 17))
                            .foregroundStyle(GardenPalette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(20)
            }
            .background(GardenPalette.canvas)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

// MARK: - Previews
#Preview("Help") {
    struct Host: View {
        @State private var path: [ProfileRoute] = []
        var body: some View {
            HelpView(path: $path)
        }
    }
    return Host()
}

#Preview("Privacy policy") {
    PolicySheet(page: .privacy)
}
