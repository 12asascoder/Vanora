import SwiftUI

// MARK: - How should we begin

/// Plant something new, or add plants you already have.
struct BeginChoiceView: View {
    let app: AppModel
    let session: SetupSession
    let navigation: SetupNavigation
    /// Dismisses this screen (pops onboarding, or closes the add-plant cover).
    var onBack: (() -> Void)?

    var body: some View {
        SetupScaffold(onBack: onBack, headerHeight: 210, contentTop: 176) {
            SetupGardenHeader(focus: ScenePoint(xUnits: 40, yUnits: 52), unit: 5.4)
        } content: {
            Text("Your garden is ready to plant")
                .gardenEyebrow()
            Text("How should we begin, \(app.profile.displayName)?")
                .font(GardenFont.rounded(28))
                .foregroundStyle(GardenPalette.ink)
            choice(
                .discover,
                title: "Plant something new",
                detail: "Discover plants that suit your space, weather and goals.",
                art: discoverArt
            )
            choice(
                .existing,
                title: "Add plants I already have",
                detail: "Bring your existing plants into your garden with a photo or search.",
                art: existingArt
            )
        } actions: {
            Button("Continue") {
                navigation.push(session.start == .discover ? .goals : .meetPlants)
            }
            .buttonStyle(SetupButtonStyle())
        }
    }

    private func choice(_ start: SetupSession.Start, title: String, detail: String, art: some View) -> some View {
        let isOn = session.start == start
        return Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                session.start = start
            }
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                art
                    .frame(height: 104)
                    .frame(maxWidth: .infinity)
                    .clipped()
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(title)
                            .font(GardenFont.rounded(19))
                            .foregroundStyle(GardenPalette.ink)
                        Text(detail)
                            .font(.system(size: 15))
                            .foregroundStyle(GardenPalette.inkSecondary)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                    OptionTick(isOn: isOn)
                }
                .padding(16)
            }
            .background(GardenPalette.surface)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(isOn ? GardenPalette.forest : GardenPalette.border, lineWidth: isOn ? 2.5 : 1)
            )
            .shadow(color: GardenPalette.shadow.opacity(0.1), radius: 6, y: 4)
        }
        .buttonStyle(GardenPressStyle())
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private var discoverArt: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(
                colors: [Color(gardenHex: 0xF7D9BC), GardenPalette.sageSoft],
                startPoint: .top,
                endPoint: .bottom
            )
            LinearGradient(
                colors: [Color(gardenHex: 0x7A5A3A), Color(gardenHex: 0x5A3F2A)],
                startPoint: .top,
                endPoint: .bottom
            )
                .frame(height: 44)
            HStack(alignment: .bottom, spacing: 0) {
                artImage("plant-tulsi-healthy")
                artImage("plant-tomato-healthy")
                artImage("plant-fern-healthy")
            }
            .padding(.bottom, 6)
        }
    }

    private var existingArt: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(
                colors: [Color(gardenHex: 0xFBE3D3), Color(gardenHex: 0xF3E3C9)],
                startPoint: .top,
                endPoint: .bottom
            )
            HStack(alignment: .bottom, spacing: 18) {
                artImage("pot-peaceLily-healthy")
                artImage("plant-moneyPlant-pot")
            }
            .offset(y: 10)
        }
        .overlay(alignment: .topLeading) {
            Label("Identify with a photo", systemImage: "camera")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(GardenPalette.ink)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Capsule().fill(GardenPalette.surface.opacity(0.92)))
                .padding(12)
        }
    }

    private func artImage(_ name: String) -> some View {
        Image(name)
            .resizable()
            .aspectRatio(180 / 140, contentMode: .fit)
            .frame(height: 96)
    }
}

// MARK: - Goals

/// "What would you love to grow?" Pick any number of goals.
struct GoalsView: View {
    let app: AppModel
    let navigation: SetupNavigation

    var body: some View {
        SetupScaffold(onBack: navigation.back, step: 1) {
            Text("Your goals")
                .gardenEyebrow()
            Text("What would you love to grow?")
                .font(GardenFont.rounded(28))
                .foregroundStyle(GardenPalette.ink)
            Text("Pick as many as you like. We’ll shape your suggestions around them.")
                .font(.system(size: 15))
                .foregroundStyle(GardenPalette.inkSecondary)
                .padding(.bottom, 2)
            ForEach(GrowGoal.allCases) { goal in
                Button {
                    toggle(goal)
                } label: {
                    ChoiceRow(
                        artName: goal.artName,
                        title: goal.title,
                        subtitle: "",
                        isOn: app.goals.contains(goal),
                        tint: goal.tint
                    )
                }
                .buttonStyle(GardenPressStyle())
            }
        } actions: {
            Button(app.goals.isEmpty ? "Choose at least one" : "Next") {
                navigation.push(.spaces)
            }
            .buttonStyle(SetupButtonStyle())
            .disabled(app.goals.isEmpty)
        }
    }

    private func toggle(_ goal: GrowGoal) {
        if app.goals.contains(goal) {
            app.goals.remove(goal)
        } else {
            app.goals.insert(goal)
        }
        app.save()
    }
}

// MARK: - Spaces

/// "Where will your plants live?" and how much sun they get.
struct SpacesView: View {
    let app: AppModel
    let navigation: SetupNavigation

    private let columns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]

    var body: some View {
        SetupScaffold(onBack: navigation.back, step: 2, headerHeight: 200, contentTop: 166) {
            SetupGardenHeader(focus: ScenePoint(xUnits: 34, yUnits: 46), unit: 5.2)
        } content: {
            Text("Your spaces")
                .gardenEyebrow()
            Text("Where will your plants live?")
                .font(GardenFont.rounded(28))
                .foregroundStyle(GardenPalette.ink)
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(GrowSpace.allCases) { space in
                    Button {
                        toggle(space)
                    } label: {
                        PlaceTile(
                            symbol: space.placement.symbol,
                            colors: space.placement.colors,
                            title: space.title,
                            subtitle: space.subtitle,
                            isOn: app.spaces.contains(space)
                        )
                    }
                    .buttonStyle(GardenPressStyle())
                }
            }
            Text("How much direct sun?")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(GardenPalette.ink)
            sunPicker
            if app.spaces.contains(.balcony) || app.spaces.contains(.terrace) {
                let tipLead = Text("\(app.profile.city ?? "Local") tip: ").bold()
                SetupNotice(
                    symbol: "sun.max",
                    text: Text(
                        "\(tipLead)we’ll favour heat-tough plants for sunny spots."
                    )
                )
            }
        } actions: {
            Button(app.spaces.isEmpty ? "Choose at least one space" : "Find my plants") {
                navigation.push(.recommendations)
            }
            .buttonStyle(SetupButtonStyle())
            .disabled(app.spaces.isEmpty)
        }
    }

    private var sunPicker: some View {
        VStack(spacing: 10) {
            ForEach(SunAmount.allCases) { amount in
                let isOn = app.sun == amount
                Button {
                    app.sun = amount
                    app.save()
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(amount.title)
                                .font(.system(size: 16, weight: .semibold))
                            Text(amount.hint)
                                .font(.system(size: 13))
                                .foregroundStyle(
                                    isOn ? GardenPalette.surface.opacity(0.85) : GardenPalette.inkSecondary
                                )
                        }
                        Spacer()
                        OptionTick(isOn: isOn)
                    }
                    .foregroundStyle(isOn ? GardenPalette.surface : GardenPalette.ink)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 14)
                    .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(isOn ? GardenPalette.forest : GardenPalette.surface)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(isOn ? GardenPalette.forest : GardenPalette.borderStrong, lineWidth: 1)
                    )
                }
                .buttonStyle(GardenPressStyle())
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
    }

    private func toggle(_ space: GrowSpace) {
        if app.spaces.contains(space) {
            app.spaces.remove(space)
        } else {
            app.spaces.insert(space)
        }
        app.save()
    }
}

// MARK: - Previews
#Preview("Begin choice") {
    BeginChoiceView(
        app: AppModel(storageURL: nil),
        session: SetupSession(),
        navigation: .preview
    )
}

#Preview("Goals") {
    GoalsView(app: AppModel(storageURL: nil), navigation: .preview)
}

#Preview("Spaces") {
    SpacesView(app: AppModel(storageURL: nil), navigation: .preview)
}
