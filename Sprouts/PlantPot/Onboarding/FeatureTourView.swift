import SwiftUI

// MARK: - Tour content

/// One stop on the feature tour.
struct TourStop: Identifiable, Hashable {
    let id: Int
    let eyebrow: String
    let title: String
    let detail: String
    /// Camera positions for each stage of the stop: focus point and zoom.
    let cameras: [TourCamera]
    /// Seconds before each stage after the first.
    let stageDelays: [Double]
}

struct TourCamera: Equatable, Hashable {
    let focus: ScenePoint
    let unit: CGFloat
}

enum TourContent {
    static let stops: [TourStop] = [
        TourStop(
            id: 0,
            eyebrow: "Daily care · 1 of 4", title: "Grow with daily care.",
            detail: "Watering schedules, sunlight tips and reminders made for each of your plants.",
            cameras: [TourCamera(focus: ScenePoint(xUnits: 36, yUnits: 61), unit: 9.5)],
            stageDelays: [1.4, 2.0]
        ),
        TourStop(
            id: 1,
            eyebrow: "Care plans · 2 of 4", title: "A routine for every plant.",
            detail: "Plans adapt to your local weather, so you water when it matters and skip when it rains.",
            cameras: [TourCamera(focus: ScenePoint(xUnits: 68, yUnits: 92), unit: 10)],
            stageDelays: [1.2, 1.8, 1.8]
        ),
        TourStop(
            id: 2,
            eyebrow: "Plant clinic · 3 of 4", title: "Every plant deserves a second chance.",
            detail: "Snap a photo. AI spots what’s wrong, then guides treatment and recovery day by day.",
            // Framed for the garden band above the caption (not full-screen), matching Doctor home.
            cameras: [TourCamera(focus: ScenePoint(xUnits: 23, yUnits: 136), unit: 9.2)],
            stageDelays: [1.6, 2.0, 2.0]
        ),
        TourStop(
            id: 3,
            eyebrow: "Plant food · 4 of 4", title: "Turn everyday waste into plant care.",
            detail: "Tested recipes from banana peels, eggshells and dry leaves, with step-by-step guidance.",
            cameras: [
                TourCamera(focus: ScenePoint(xUnits: 78, yUnits: 136), unit: 9.0),
                TourCamera(focus: ScenePoint(xUnits: 78, yUnits: 136), unit: 9.0),
                TourCamera(focus: ScenePoint(xUnits: 81, yUnits: 118), unit: 8.6)
            ],
            stageDelays: [2.6, 2.0]
        )
    ]
}

// MARK: - Tour

/// Four features on one garden, paged with a native SwiftUI `TabView` page style.
struct FeatureTourView: View {
    let navigation: SetupNavigation

    @State private var selection = 0
    @State private var stage = 0

    private var stop: TourStop { TourContent.stops[selection] }
    private var isLast: Bool { selection == TourContent.stops.count - 1 }
    private var camera: TourCamera { stop.cameras[min(stage, stop.cameras.count - 1)] }

    /// Height of the swipeable caption under the garden. Kept in sync with `pageCaption`.
    private var captionHeight: CGFloat { isLast ? 340 : 260 }

    var body: some View {
        GeometryReader { proxy in
            // Camera focus is relative to this band only. Using the full screen put the
            // clinic / fertiliser corner under the cream caption, so those stops looked empty.
            let gardenHeight = max(proxy.size.height - captionHeight + 28, 280)
            ZStack(alignment: .top) {
                SetupGardenHeader(
                    focus: camera.focus,
                    unit: camera.unit,
                    plants: tourPlants,
                    showsGardener: false
                ) { viewport, time in
                    TourOverlays(stopIndex: selection, stage: stage, viewport: viewport, time: time)
                }
                .frame(width: proxy.size.width, height: gardenHeight)
                .clipped()
                .animation(.easeInOut(duration: 1.1), value: camera)

                vignette(gardenHeight: gardenHeight)
                    .frame(width: proxy.size.width, height: gardenHeight)
                    .allowsHitTesting(false)

                VStack(spacing: 0) {
                    topBar
                    Spacer(minLength: 0)
                    pageCaption
                }
                .frame(width: proxy.size.width, height: proxy.size.height)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .background(GardenPalette.canvas)
        .ignoresSafeArea()
        .toolbar(.hidden, for: .navigationBar)
        .onChange(of: selection) { _, _ in
            stage = 0
        }
        .task(id: selection) {
            await playStages()
        }
    }

    private func vignette(gardenHeight: CGFloat) -> some View {
        VStack(spacing: 0) {
            LinearGradient(colors: [GardenPalette.skyTop.opacity(0.9), .clear], startPoint: .top, endPoint: .bottom)
                .frame(height: 110)
            Spacer(minLength: 0)
            LinearGradient(
                gradient: Gradient(stops: [
                    Gradient.Stop(color: GardenPalette.canvas.opacity(0), location: 0),
                    Gradient.Stop(color: GardenPalette.canvas.opacity(0.85), location: 0.55),
                    Gradient.Stop(color: GardenPalette.canvas, location: 1)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: min(120, gardenHeight * 0.22))
        }
    }

    /// Native page view — swipe between feature stops.
    private var pageCaption: some View {
        TabView(selection: $selection) {
            ForEach(TourContent.stops) { stop in
                tourPage(stop)
                    .tag(stop.id)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .frame(height: captionHeight)
        .animation(.easeInOut(duration: 0.25), value: isLast)
    }

    private func tourPage(_ stop: TourStop) -> some View {
        let last = stop.id == TourContent.stops.count - 1
        return VStack(alignment: .leading, spacing: 0) {
            progressBars
                .padding(.bottom, 14)
            Text(stop.eyebrow)
                .gardenEyebrow()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, 8)
            Text(stop.title)
                .font(GardenFont.rounded(30))
                .foregroundStyle(GardenPalette.ink)
                .frame(maxWidth: .infinity, minHeight: 68, alignment: .topLeading)
                .fixedSize(horizontal: false, vertical: true)
            Text(stop.detail)
                .font(.system(size: 15))
                .foregroundStyle(GardenPalette.inkSecondary)
                .frame(maxWidth: .infinity, minHeight: 40, alignment: .topLeading)
                .padding(.top, 6)
            if last {
                recipeBadge
                    .padding(.top, 12)
                nextButton
                    .padding(.top, 16)
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(.horizontal, 24)
        .padding(.top, 36)
        .padding(.bottom, 20)
        .background {
            VStack(spacing: 0) {
                LinearGradient(
                    colors: [GardenPalette.canvas.opacity(0), GardenPalette.canvas],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 36)
                GardenPalette.canvas
            }
        }
    }

    private var tourPlants: [GardenPlant] {
        let k5Health: PlantHealth = selection < 1 || (selection == 1 && stage < 2) ? .needsCare
            : (selection == 1 && stage == 2 ? .recovering : .thriving)
        let lilyHealth: PlantHealth = selection < 2 || (selection == 2 && stage < 2) ? .needsCare
            : (selection == 2 && stage == 2 ? .recovering : .thriving)
        return GardenPlant.decorative + [
            GardenPlant(
                id: "tour-tomato", name: "Tomato", kind: .tomato, health: k5Health, spot: "",
                base: ScenePoint(xUnits: 73.53, yUnits: 87.53), tagY: 0
            ),
            GardenPlant(
                id: "tour-lily", name: "Peace lily", kind: .peaceLily, health: lilyHealth, spot: "",
                base: ScenePoint(xUnits: 21, yUnits: 134.9), scale: 0.72, tagY: 0, isPotted: true
            )
        ]
    }

    private var topBar: some View {
        HStack {
            GardenCircleButton(systemImage: "chevron.left", isFilled: false, label: "Back") {
                if selection == 0 {
                    navigation.back()
                } else {
                    withAnimation(.easeInOut(duration: 0.35)) {
                        selection -= 1
                    }
                }
            }
            Spacer()
            Button {
                navigation.push(.begin)
            } label: {
                Text("Skip")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(GardenPalette.ink)
                    .padding(.horizontal, 14)
                    .frame(height: 36)
                    .background(Capsule().fill(GardenPalette.surface.opacity(0.92)))
                    .overlay(Capsule().strokeBorder(GardenPalette.borderStrong, lineWidth: 1))
            }
            .buttonStyle(GardenPressStyle())
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    private var progressBars: some View {
        HStack(spacing: 6) {
            ForEach(TourContent.stops) { stop in
                Capsule()
                    .fill(stop.id <= selection ? GardenPalette.forest : GardenPalette.wood.opacity(0.22))
                    .frame(height: 4)
            }
        }
        .frame(width: 132, alignment: .leading)
        .accessibilityLabel("Feature \(selection + 1) of \(TourContent.stops.count)")
    }

    private var recipeBadge: some View {
        Label("Only tested recipes. Never random mixes.", systemImage: "checkmark.shield")
            .font(.system(size: 13))
            .foregroundStyle(GardenPalette.careInk)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color(gardenHex: 0xF7E7BF)))
    }

    private var nextButton: some View {
        Button("Next") {
            navigation.push(.begin)
        }
        .buttonStyle(SetupButtonStyle())
    }

    private func playStages() async {
        for delay in stop.stageDelays {
            try? await Task.sleep(for: .seconds(delay))
            if Task.isCancelled {
                return
            }
            withAnimation(.easeInOut(duration: 1.2)) {
                stage += 1
            }
        }
        guard isLast == false else {
            return
        }
        try? await Task.sleep(for: .seconds(1.1))
        if Task.isCancelled {
            return
        }
        withAnimation(.easeInOut(duration: 0.45)) {
            selection = min(selection + 1, TourContent.stops.count - 1)
        }
    }
}

// MARK: - Previews
#Preview("Feature tour") {
    FeatureTourView(navigation: .preview)
}
