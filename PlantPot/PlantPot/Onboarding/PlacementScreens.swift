import SwiftUI

// MARK: - Where is it kept

/// "Where is it kept?" Picks the spot, which sets the watering rhythm and the plant's garden slot.
struct PlacementView: View {
    let app: AppModel
    let session: SetupSession
    let navigation: SetupNavigation
    let canGoBack: Bool

    @State private var isGardenFull = false
    @FocusState private var isNaming: Bool

    private let columns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]

    private var canAdd: Bool {
        session.candidate != nil
            && (session.placement != .custom || !session.customSpot.trimmingCharacters(in: .whitespaces).isEmpty)
    }

    var body: some View {
        SetupScaffold(onBack: canGoBack ? navigation.back : nil, step: 3) {
            if let plant = session.candidate {
                candidateCard(plant)
            }
            Text("Almost there")
                .gardenEyebrow()
            Text("Where is it kept?")
                .font(GardenFont.rounded(28))
                .foregroundStyle(GardenPalette.ink)
            Text("Light and shelter change how often it needs water.")
                .font(.system(size: 13))
                .foregroundStyle(GardenPalette.inkSecondary)
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(PlantPlacement.allCases) { place in
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                            session.placement = place
                        }
                        isNaming = place == .custom
                    } label: {
                        PlaceTile(
                            symbol: place.symbol,
                            colors: place.colors,
                            title: place.title,
                            subtitle: place.subtitle,
                            isOn: session.placement == place
                        )
                    }
                    .buttonStyle(GardenPressStyle())
                }
            }
            if session.placement == .custom {
                spotNameField
                    .transition(.opacity.combined(with: .move(edge: .top)))
            } else {
                SetupNotice(symbol: "drop", text: Text(session.placement.tip(city: app.profile.cityName)))
            }
        } actions: {
            Button(canAdd || session.placement != .custom ? "Add to my garden" : "Name your spot to continue") {
                add()
            }
            .buttonStyle(SetupButtonStyle())
            .disabled(!canAdd)
        }
        .alert("Your garden is full", isPresented: $isGardenFull) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Every bed and pot has a plant. Remove one from My Garden to make room.")
        }
    }

    private func candidateCard(_ plant: CatalogPlant) -> some View {
        HStack(spacing: 12) {
            GardenPlantThumbnail(artName: plant.artName, side: 56)
            VStack(alignment: .leading, spacing: 2) {
                Text(plant.name)
                    .font(GardenFont.rounded(17))
                    .foregroundStyle(GardenPalette.ink)
                Text(plant.careLine)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(GardenPalette.inkTertiary)
            }
            Spacer()
            if let confidence = session.candidateConfidence {
                Text("\(confidence)% match")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(GardenPalette.okInk)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(GardenPalette.okSoft))
            }
        }
        .padding(.vertical, 10)
        .padding(.leading, 10)
        .padding(.trailing, 14)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(GardenPalette.surface))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(GardenPalette.border, lineWidth: 1)
        )
    }

    private var spotNameField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Name this spot")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(GardenPalette.ink)
            TextField("e.g. Kitchen shelf", text: Bindable(session).customSpot)
                .focused($isNaming)
                .submitLabel(.done)
                .onSubmit(add)
                .padding(.horizontal, 16)
                .frame(height: 52)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(GardenPalette.surface))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(GardenPalette.forest, lineWidth: 2)
                )
        }
    }

    private func add() {
        guard canAdd, let plant = session.candidate else {
            return
        }
        let spot = session.placement == .custom ? session.customSpot : nil
        guard let added = app.addPlant(plant, placement: session.placement, spotName: spot) else {
            isGardenFull = true
            return
        }
        session.lastAdded = added
        navigation.push(.added)
    }
}

// MARK: - Added

/// The new plant appears in its slot; we ask if it was watered so today's task + streak stay accurate.
struct AddedView: View {
    let app: AppModel
    let session: SetupSession
    let navigation: SetupNavigation

    @State private var wateredToday: Bool?

    var body: some View {
        if let plant = session.lastAdded {
            content(for: plant)
        } else {
            Color.clear.onAppear(perform: navigation.back)
        }
    }

    private func content(for plant: GardenPlant) -> some View {
        SetupScaffold(onBack: nil, headerHeight: 470, contentTop: 430) {
            addedHeader(for: plant)
        } content: {
            addedCopy(for: plant)
        } actions: {
            addedActions(for: plant)
        }
    }

    private func addedHeader(for plant: GardenPlant) -> some View {
        SetupGardenHeader(
            focus: ScenePoint(xUnits: plant.base.xUnits + 2, yUnits: plant.base.yUnits - 11.5),
            unit: 7.2,
            plants: app.plants
        ) { viewport, time in
            StationEffectCanvas(viewport: viewport, time: time, effect: .feed, point: plant.base)
            GardenTagView(
                title: plant.name,
                subtitle: "Just added · \(plant.spot)",
                health: .thriving,
                isSelected: false
            )
            .gardenPinned(
                bottomCenter: viewport.worldPoint(ScenePoint(xUnits: plant.base.xUnits, yUnits: plant.tagY))
            )
        }
    }

    @ViewBuilder
    private func addedCopy(for plant: GardenPlant) -> some View {
        Text("Added to your garden")
            .gardenEyebrow()
        Text("\(plant.name) has a home")
            .font(GardenFont.rounded(28))
            .foregroundStyle(GardenPalette.ink)
        HStack(spacing: 6) {
            pill(plant.spot, symbol: "mappin", fill: Color(gardenHex: 0xF3E3C9), ink: GardenPalette.woodInk)
            pill("Water every day", symbol: "drop", fill: GardenPalette.waterSoft, ink: GardenPalette.water)
            pill("Thriving", symbol: "circle.fill", fill: GardenPalette.okSoft, ink: GardenPalette.okInk)
        }
        if wateredToday == nil {
            Text("Did you water \(plant.name) today?")
                .font(GardenFont.rounded(19))
                .foregroundStyle(GardenPalette.ink)
                .padding(.top, 4)
            Text("This updates today’s care task and your streak.")
                .font(.system(size: 15))
                .foregroundStyle(GardenPalette.inkSecondary)
                .fixedSize(horizontal: false, vertical: true)
        } else if wateredToday == true {
            SetupNotice(
                symbol: "checkmark.circle.fill",
                text: Text("Watered today. Today’s water task is done and your streak is up to date."),
                tone: .success
            )
        } else {
            SetupNotice(
                symbol: "drop",
                text: Text("We’ll keep “Water \(plant.name)” on today’s list until you do."),
                tone: .tip
            )
        }
    }

    @ViewBuilder
    private func addedActions(for plant: GardenPlant) -> some View {
        if wateredToday == nil {
            Button("Yes, I watered it") {
                answer(watered: true, plantID: plant.id)
            }
            .buttonStyle(SetupButtonStyle())
            Button("Not yet") {
                answer(watered: false, plantID: plant.id)
            }
            .buttonStyle(SetupButtonStyle(kind: .secondary))
        } else {
            Button {
                navigation.addAnother()
            } label: {
                Label("Add another plant", systemImage: "plus")
            }
            .buttonStyle(SetupButtonStyle(kind: .secondary))
            Button("Go to My Garden") {
                navigation.finish(true)
            }
            .buttonStyle(SetupButtonStyle())
        }
    }

    private func answer(watered: Bool, plantID: String) {
        app.confirmAddedPlantWatering(plantID: plantID, wateredToday: watered)
        withAnimation(.easeInOut(duration: 0.25)) {
            wateredToday = watered
        }
        Haptics.success()
    }

    private func pill(_ text: String, symbol: String, fill: Color, ink: Color) -> some View {
        Label(text, systemImage: symbol)
            .font(.system(size: 12, weight: .medium))
            .imageScale(.small)
            .foregroundStyle(ink)
            .lineLimit(1)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Capsule().fill(fill))
    }

}

// MARK: - Previews
#Preview("Placement") {
    let session = SetupSession()
    session.candidate = PlantCatalog.all.first
    return PlacementView(
        app: AppModel(storageURL: nil),
        session: session,
        navigation: .preview,
        canGoBack: true
    )
}

#Preview("Added") {
    let app = AppModel.previewWithPlants()
    let session = SetupSession()
    session.lastAdded = app.plants.first
    return AddedView(app: app, session: session, navigation: .preview)
}
