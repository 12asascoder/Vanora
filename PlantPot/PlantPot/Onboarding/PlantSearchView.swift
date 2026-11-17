import SwiftUI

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
        SetupScaffold(
            onBack: navigation.back,
            step: 2,
            content: {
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
            },
            actions: {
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
        )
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
                    isOn: plant.id == selectedID,
                    photoName: plant.name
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

#Preview("Plant search") {
    PlantSearchView(session: SetupSession(), navigation: .preview)
}
