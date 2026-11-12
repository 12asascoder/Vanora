import PhotosUI
import SwiftUI

// MARK: - Meet your plants

/// "Let's meet your plants": take a photo, choose one, or find the plant by name.
struct MeetPlantsView: View {
    let session: SetupSession
    let navigation: SetupNavigation

    @State private var pickedItem: PhotosPickerItem?

    var body: some View {
        SetupScaffold(onBack: navigation.back, headerHeight: 200, contentTop: 166) {
            SetupGardenHeader(focus: ScenePoint(xUnits: 34, yUnits: 52), unit: 6.2)
        } content: {
            Text("Add plants I already have")
                .gardenEyebrow()
            Text("Let’s meet your plants")
                .font(GardenFont.rounded(28))
                .foregroundStyle(GardenPalette.ink)
            Text("Snap a photo and we’ll recognise it, or find it by name.")
                .font(.system(size: 15))
                .foregroundStyle(GardenPalette.inkSecondary)
            photoCard
            findByNameRow
            Text("You can add more plants or fix a match anytime.")
                .font(.system(size: 13))
                .foregroundStyle(GardenPalette.inkSecondary)
                .frame(maxWidth: .infinity)
        } actions: {
            EmptyView()
        }
        .onChange(of: pickedItem) { _, item in
            loadPhoto(item)
        }
    }

    private var findByNameRow: some View {
        Button {
            navigation.push(.search)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "pencil")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(GardenPalette.forest)
                    .frame(width: 44, height: 44)
                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(GardenPalette.sageSoft))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Find it by name")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(GardenPalette.ink)
                    Text("Browse popular plants or search")
                        .font(.system(size: 13))
                        .foregroundStyle(GardenPalette.inkSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(GardenPalette.inkTertiary)
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(GardenPalette.surface))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(
                    GardenPalette.border,
                    lineWidth: 1
                )
            )
        }
        .buttonStyle(GardenPressStyle())
    }

    private var photoCard: some View {
        VStack(spacing: 10) {
            Button {
                session.photo = nil
                session.matches = []
                navigation.push(.camera)
            } label: {
                VStack(spacing: 10) {
                    Image(systemName: "camera")
                        .font(.system(size: 30, weight: .regular))
                        .foregroundStyle(GardenPalette.forest)
                        .frame(width: 72, height: 72)
                        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(GardenPalette.sageSoft))
                        .symbolEffect(.pulse)
                    Text("Take a photo")
                        .font(GardenFont.rounded(19))
                        .foregroundStyle(GardenPalette.ink)
                    Text("Fill the frame with leaves or flowers. Daylight works best.")
                        .font(.system(size: 13))
                        .foregroundStyle(GardenPalette.inkSecondary)
                        .multilineTextAlignment(.center)
                }
            }
            .buttonStyle(GardenPressStyle())
            PhotosPicker(selection: $pickedItem, matching: .images) {
                Label("Choose from Photos", systemImage: "photo")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(GardenPalette.forest)
                    .padding(.horizontal, 16)
                    .frame(height: 38)
                    .background(Capsule().fill(GardenPalette.surface))
                    .overlay(Capsule().strokeBorder(GardenPalette.borderStrong, lineWidth: 1))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 20)
        .padding(.top, 34)
        .padding(.bottom, 26)
        .background(RoundedRectangle(cornerRadius: 26, style: .continuous).fill(GardenPalette.surface))
        .overlay(
            CornerBrackets(length: 40, radius: 18)
                .stroke(GardenPalette.forest, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .padding(12)
        )
    }

    private func loadPhoto(_ item: PhotosPickerItem?) {
        guard let item else {
            return
        }
        Task { @MainActor in
            if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                session.photo = image
                session.matches = []
                pickedItem = nil
                navigation.push(.identify)
            }
        }
    }
}

// MARK: - Recognising

/// Shows the photo while the plant is recognised, then the best matches.
struct IdentifyView: View {
    let session: SetupSession
    let navigation: SetupNavigation
    var identifier: any PlantIdentifying = DemoPlantIdentifier()

    @State private var selectedID: String?
    @State private var hasFinished = false

    private var selected: PlantMatch? {
        session.matches.first { $0.id == selectedID } ?? session.matches.first
    }

    var body: some View {
        SetupScaffold(onBack: navigation.back, step: 2) {
            IdentifyPhotoCard(photo: session.photo, isScanning: !hasFinished, badge: badgeText)
            if !hasFinished {
                VStack(spacing: 6) {
                    Text("Recognising your plant…")
                        .font(GardenFont.rounded(19))
                        .foregroundStyle(GardenPalette.ink)
                    Text("Comparing leaf shape, colour and pattern.")
                        .font(.system(size: 15))
                        .foregroundStyle(GardenPalette.inkSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
            } else if session.matches.isEmpty {
                let emptyLead = Text("We couldn’t recognise this plant. ").bold()
                SetupNotice(
                    symbol: "exclamationmark.triangle",
                    text: Text(
                        "\(emptyLead)Try a closer photo in daylight, or find it by name."
                    ),
                    tone: .warning
                )
                Button {
                    navigation.back()
                } label: {
                    Label("Retake photo", systemImage: "camera")
                }
                .buttonStyle(SetupButtonStyle(kind: .secondary))
            } else {
                matchList
            }
        } actions: {
            if hasFinished {
                if let selected {
                    Button("Add \(selected.plant.name)") {
                        session.reset(for: selected.plant, confidence: selected.confidence)
                        navigation.push(.placement)
                    }
                    .buttonStyle(SetupButtonStyle())
                } else {
                    Button("Find it by name") {
                        navigation.push(.search)
                    }
                    .buttonStyle(SetupButtonStyle())
                }
            }
        }
        .task {
            await identify()
        }
    }

    private var badgeText: String? {
        guard hasFinished, let best = session.matches.first else {
            return nil
        }
        return "\(best.confidence)% match · \(best.plant.name)"
    }

    @ViewBuilder private var matchList: some View {
        Text("Best match")
            .gardenEyebrow()
        Text("Is this your plant?")
            .font(GardenFont.rounded(22))
            .foregroundStyle(GardenPalette.ink)
        ForEach(session.matches) { match in
            Button {
                selectedID = match.id
            } label: {
                ChoiceRow(
                    artName: match.plant.artName,
                    title: match.plant.name,
                    subtitle: match.plant.careLine,
                    isOn: match.id == selected?.id
                ) {
                    MatchScore(confidence: match.confidence)
                }
            }
            .buttonStyle(GardenPressStyle())
        }
        Button("None of these? Find it by name") {
            navigation.push(.search)
        }
        .buttonStyle(SetupButtonStyle(kind: .tertiary))
        .frame(maxWidth: .infinity)
    }

    private func identify() async {
        guard session.matches.isEmpty else {
            hasFinished = true
            return
        }
        hasFinished = false
        let matches = await identifier.identify(session.photo)
        session.matches = matches
        selectedID = matches.first?.id
        withAnimation(.easeInOut(duration: 0.35)) {
            hasFinished = true
        }
    }
}

/// Percentage with a small bar.
struct MatchScore: View {
    let confidence: Int

    var body: some View {
        VStack(alignment: .trailing, spacing: 4) {
            Text("\(confidence)%")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(confidence > 50 ? GardenPalette.okInk : GardenPalette.inkSecondary)
            ZStack(alignment: .leading) {
                Capsule().fill(GardenPalette.sunken)
                Capsule()
                    .fill(confidence > 50 ? GardenPalette.forest : GardenPalette.wood)
                    .frame(width: max(2, 56 * CGFloat(confidence) / 100))
            }
            .frame(width: 56, height: 6)
        }
    }
}

/// The photo being recognised, with a scanning sweep while it works.
struct IdentifyPhotoCard: View {
    let photo: UIImage?
    let isScanning: Bool
    let badge: String?

    @State private var sweep = false

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            if let photo {
                Image(uiImage: photo)
                    .resizable()
                    .scaledToFill()
            } else {
                SetupGardenHeader(focus: ScenePoint(xUnits: 26, yUnits: 54), unit: 10)
            }
            if isScanning {
                GeometryReader { proxy in
                    LinearGradient(
                        colors: [.clear, GardenPalette.forest.opacity(0.35), .clear],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 40)
                    .offset(y: sweep ? proxy.size.height - 20 : -20)
                }
                .onAppear {
                    withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) {
                        sweep = true
                    }
                }
            }
            if let badge {
                Label(badge, systemImage: "checkmark")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(GardenPalette.okInk)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 7)
                    .background(Capsule().fill(GardenPalette.okSoft))
                    .padding(12)
                    .transition(.opacity)
            }
        }
        .frame(height: 250)
        .frame(maxWidth: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .shadow(color: Color(gardenHex: 0x281E14).opacity(0.25), radius: 15, y: 14)
        .accessibilityLabel(badge ?? "Your plant photo")
    }
}

// MARK: - Find by name

/// "Which plant is it?" Search the catalogue.
struct PlantSearchView: View {
    let session: SetupSession
    let navigation: SetupNavigation

    @State private var query = ""
    @State private var selectedID: String?

    private var results: [CatalogPlant] { PlantCatalog.search(query) }
    private var selected: CatalogPlant? { results.first { $0.id == selectedID } }

    var body: some View {
        SetupScaffold(onBack: navigation.back, step: 2) {
            Text("Find it by name")
                .gardenEyebrow()
            Text("Which plant is it?")
                .font(GardenFont.rounded(28))
                .foregroundStyle(GardenPalette.ink)
            searchField
            Text(query.isEmpty ? "Popular plants" : "\(results.count) \(results.count == 1 ? "result" : "results")")
                .gardenEyebrow()
                .padding(.top, 4)
            resultsList
            if results.isEmpty {
                SetupNotice(
                    symbol: "magnifyingglass",
                    text: Text(
                        "No plants match “\(query)”. Check the spelling, or take a photo and we’ll recognise it."
                    )
                )
            }
        } actions: {
            Button(selected.map { "Add \($0.name)" } ?? "Choose a plant") {
                guard let selected else {
                    return
                }
                session.reset(for: selected)
                navigation.push(.placement)
            }
            .buttonStyle(SetupButtonStyle())
            .disabled(selected == nil)
        }
    }

    private var resultsList: some View {
        ForEach(results) { plant in
            Button {
                selectedID = plant.id
            } label: {
                ChoiceRow(
                    artName: plant.artName,
                    title: plant.name,
                    subtitle: plant.careLine,
                    isOn: plant.id == selectedID
                )
            }
            .buttonStyle(GardenPressStyle())
        }
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundStyle(GardenPalette.inkTertiary)
            TextField("Search plant name", text: $query).autocorrectionDisabled().submitLabel(.search)
        }
        .padding(.horizontal, 16)
        .frame(height: 52)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(GardenPalette.surface))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(GardenPalette.forest, lineWidth: 2)
        )
    }
}

// MARK: - Previews
#Preview("Meet plants") {
    MeetPlantsView(session: SetupSession(), navigation: .preview)
}

#Preview("Identify") {
    IdentifyView(session: SetupSession(), navigation: .preview)
}

#Preview("Plant search") {
    PlantSearchView(session: SetupSession(), navigation: .preview)
}
