import SwiftUI

// MARK: - Decorative garden

extension GardenPlant {
    /// Plants that fill the beds in the splash, welcome and tour scenes (not the user's own).
    static let decorative: [GardenPlant] = decorSpots.enumerated().compactMap { index, spot in
        guard let kind = GardenPlantKind(rawValue: spot.kind) else {
            return nil
        }
        return GardenPlant(
            id: "decor-\(index)", name: "", kind: kind, health: .thriving, spot: "",
            base: ScenePoint(xUnits: spot.xUnits, yUnits: spot.yUnits), tagY: 0
        )
    }

    private static let decorSpots: [DecorSpot] = [
        DecorSpot(kind: "peaceLily", xUnits: 26.5, yUnits: 76.5),
        DecorSpot(kind: "fern", xUnits: 38.6, yUnits: 81.5),
        DecorSpot(kind: "snakePlant", xUnits: 27, yUnits: 82),
        DecorSpot(kind: "tulsi", xUnits: 27.5, yUnits: 87.5),
        DecorSpot(kind: "tomato", xUnits: 73, yUnits: 76.7),
        DecorSpot(kind: "tomato", xUnits: 83.5, yUnits: 81),
        DecorSpot(kind: "aloeVera", xUnits: 61.4, yUnits: 81.5),
        DecorSpot(kind: "tulsi", xUnits: 73.5, yUnits: 87.5),
        DecorSpot(kind: "snakePlant", xUnits: 27, yUnits: 108),
        DecorSpot(kind: "fern", xUnits: 38.6, yUnits: 107.5),
        DecorSpot(kind: "aloeVera", xUnits: 84.5, yUnits: 107.5),
        DecorSpot(kind: "tulsi", xUnits: 73, yUnits: 108)
    ]
}

/// Where one decorative plant sits.
private struct DecorSpot {
    let kind: String
    let xUnits: Double
    let yUnits: Double
}

// MARK: - Splash

/// PlantLogo garden splash; matches the launch image and auto-continues (no tap).
struct SplashView: View {
    let onContinue: () -> Void

    @State private var didContinue = false

    var body: some View {
        ZStack {
            SetupGardenHeader(focus: ScenePoint(xUnits: 50, yUnits: 75), unit: 5.63, plants: GardenPlant.decorative)
            RadialGradient(
                gradient: Gradient(stops: [
                    Gradient.Stop(color: GardenPalette.canvas.opacity(0.88), location: 0.25),
                    Gradient.Stop(color: GardenPalette.canvas.opacity(0.55), location: 0.7),
                    Gradient.Stop(color: GardenPalette.canvas.opacity(0.35), location: 1)
                ]),
                center: UnitPoint(x: 0.5, y: 0.44),
                startRadius: 0,
                endRadius: 420
            )
            VStack(spacing: 18) {
                LogoMark(size: 112)
                Wordmark(size: 46)
                Text("Your little world of growing possibilities")
                    .font(.system(size: 15))
                    .foregroundStyle(GardenPalette.inkSecondary)
            }
            .padding(.bottom, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(GardenPalette.canvas)
        .ignoresSafeArea()
        .toolbar(.hidden, for: .navigationBar)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Plant Pot. Your little world of growing possibilities")
        .task {
            // Wait for the garden scene to settle before advancing (avoids a blank flash).
            try? await Task.sleep(for: .milliseconds(2_200))
            guard !Task.isCancelled, !didContinue else { return }
            didContinue = true
            onContinue()
        }
    }
}

// MARK: - Get started

/// Full garden welcome with the PlantLogo mark and a Get started CTA.
struct GetStartedView: View {
    let navigation: SetupNavigation

    var body: some View {
        VStack(spacing: 0) {
            SetupGardenHeader(
                focus: ScenePoint(xUnits: 50, yUnits: 76.9),
                unit: 3.9,
                plants: GardenPlant.decorative,
                showsGardener: false
            ) { viewport, time in
                GardenGardenerView(
                    viewport: viewport,
                    time: time,
                    origin: ScenePoint(xUnits: 58.7, yUnits: 77.6)
                )
                StationEffectCanvas(
                    viewport: viewport,
                    time: time,
                    effect: .strain,
                    point: ScenePoint(xUnits: 70.2, yUnits: 82.6)
                )
                StationEffectCanvas(
                    viewport: viewport,
                    time: time,
                    effect: .feed,
                    point: ScenePoint(xUnits: 73, yUnits: 78)
                )
            }
            .frame(height: 600)
            .overlay(alignment: .bottom) {
                LinearGradient(
                    colors: [GardenPalette.canvas.opacity(0), GardenPalette.canvas],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 140)
            }
            .ignoresSafeArea(edges: .top)
            Spacer(minLength: 0)
        }
        .background(GardenPalette.canvas.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 22) {
                VStack(spacing: 10) {
                    LogoMark(size: 56)
                    Wordmark(size: 34)
                }
                Button("Get started") {
                    navigation.push(.name)
                }
                .buttonStyle(SetupButtonStyle())
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 12)
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}

// MARK: - Name

/// "What should we call you?" The name appears on the garden gate as it's typed.
struct NameView: View {
    let app: AppModel
    let navigation: SetupNavigation

    @State private var name = ""
    @State private var gender: GardenerGender = .female
    @FocusState private var isFocused: Bool

    private var trimmed: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        SetupScaffold(onBack: navigation.back, step: 1, headerHeight: 400, contentTop: 360) {
            SetupGardenHeader(
                focus: ScenePoint(xUnits: 38, yUnits: 53),
                unit: 8.4,
                showsGardener: false
            ) { viewport, time in
                GardenGateSign(text: "\(trimmed.isEmpty ? "Your" : trimmed)’s garden", viewport: viewport)
                GardenGardenerView(
                    viewport: viewport,
                    time: time,
                    asset: gender.artName,
                    origin: ScenePoint(xUnits: 52, yUnits: 58)
                )
            }
        } content: {
            Text("Let’s get acquainted")
                .gardenEyebrow()
            Text("What should we call you?")
                .font(GardenFont.rounded(28))
                .foregroundStyle(GardenPalette.ink)
            Text("We’ll paint it on your garden gate and greet you each morning.")
                .font(.system(size: 15))
                .foregroundStyle(GardenPalette.inkSecondary)
            TextField("e.g. Riya", text: $name)
                .textContentType(.givenName)
                .textInputAutocapitalization(.words)
                .submitLabel(.continue)
                .focused($isFocused)
                .onSubmit(next)
                .font(.system(size: 17))
                .padding(.horizontal, 16)
                .frame(height: 56)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(GardenPalette.surface))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(GardenPalette.forest, lineWidth: 2)
                )
                .accessibilityLabel("Your first name")
            Text("Your gardener")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(GardenPalette.inkSecondary)
            HStack(spacing: 10) {
                ForEach(GardenerGender.allCases) { option in
                    let isOn = gender == option
                    Button {
                        gender = option
                    } label: {
                        Text(option.title)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(isOn ? GardenPalette.surface : GardenPalette.ink)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(isOn ? GardenPalette.forest : GardenPalette.surface)
                            )
                            .overlay {
                                let border = isOn ? GardenPalette.forest : GardenPalette.borderStrong
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .strokeBorder(border, lineWidth: 1)
                            }
                    }
                    .buttonStyle(GardenPressStyle())
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
            Text("You can change this anytime in Settings.")
                .font(.system(size: 13))
                .foregroundStyle(GardenPalette.inkSecondary)
        } actions: {
            Button("Continue", action: next)
                .buttonStyle(SetupButtonStyle())
                .disabled(trimmed.isEmpty)
        }
        .onAppear {
            name = app.profile.name
            gender = app.profile.gardenerGender
            isFocused = true
        }
    }

    private func next() {
        guard !trimmed.isEmpty else {
            return
        }
        app.updateName(trimmed)
        app.updateGardenerGender(gender)
        navigation.push(.signIn)
    }
}

/// The wooden gate sign with the garden's name, drawn in scene space.
struct GardenGateSign: View {
    let text: String
    let viewport: GardenViewport

    var body: some View {
        let width = viewport.length(14)
        let height = viewport.length(7.6)
        ZStack(alignment: .top) {
            HStack(spacing: width * 0.52) {
                Capsule().fill(GardenPalette.woodInk).frame(width: width * 0.045)
                Capsule().fill(GardenPalette.woodInk).frame(width: width * 0.045)
            }
            .frame(height: height)
            .padding(.top, height * 0.3)
            Text(text)
                .font(GardenFont.rounded(width * 0.135, weight: .heavy))
                .foregroundStyle(GardenPalette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .padding(.horizontal, width * 0.08)
                .frame(width: width * 0.91, height: height * 0.58)
                .background(
                    RoundedRectangle(cornerRadius: width * 0.07, style: .continuous)
                        .fill(GardenPalette.woodLight)
                        .overlay(
                            RoundedRectangle(cornerRadius: width * 0.07, style: .continuous)
                                .strokeBorder(GardenPalette.wood, lineWidth: 2)
                        )
                )
                .padding(.top, height * 0.08)
                .contentTransition(.interpolate)
        }
        .frame(width: width, height: height, alignment: .top)
        .position(
            x: viewport.length(36.5) + width / 2,
            y: viewport.length(60.5) + height / 2
        )
    }
}

// MARK: - Previews
#Preview("Splash") {
    SplashView(onContinue: {})
}

#Preview("Get started") {
    GetStartedView(navigation: .preview)
}

#Preview("Name") {
    NameView(app: AppModel(storageURL: nil), navigation: .preview)
}
