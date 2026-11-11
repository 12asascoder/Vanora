import SwiftUI

// MARK: - Tour content

/// One stop on the feature tour.
struct TourStop {
    let eyebrow: String
    let title: String
    let detail: String
    /// Camera positions for each stage of the stop: focus point and zoom.
    let cameras: [TourCamera]
    /// Seconds before each stage after the first.
    let stageDelays: [Double]
}

struct TourCamera: Equatable {
    let focus: ScenePoint
    let unit: CGFloat
}

enum TourContent {
    static let stops = [
        TourStop(
            eyebrow: "Daily care · 1 of 4", title: "Grow with daily care.",
            detail: "Watering schedules, sunlight tips and reminders made for each of your plants.",
            cameras: [TourCamera(focus: ScenePoint(xUnits: 36, yUnits: 61), unit: 9.5)], stageDelays: [1.4, 2.0]
        ),
        TourStop(
            eyebrow: "Care plans · 2 of 4", title: "A routine for every plant.",
            detail: "Plans adapt to your local weather, so you water when it matters and skip when it rains.",
            cameras: [TourCamera(focus: ScenePoint(xUnits: 68, yUnits: 92), unit: 10)], stageDelays: [1.2, 1.8, 1.8]
        ),
        TourStop(
            eyebrow: "Plant clinic · 3 of 4", title: "Every plant deserves a second chance.",
            detail: "Snap a photo. AI spots what’s wrong, then guides treatment and recovery day by day.",
            cameras: [TourCamera(focus: ScenePoint(xUnits: 23, yUnits: 140), unit: 12)], stageDelays: [1.6, 2.0, 2.0]
        ),
        TourStop(
            eyebrow: "Plant food · 4 of 4", title: "Turn everyday waste into plant care.",
            detail: "Tested recipes from banana peels, eggshells and dry leaves, with step-by-step guidance.",
            cameras: [
                TourCamera(focus: ScenePoint(xUnits: 80, yUnits: 146), unit: 9.5),
                TourCamera(focus: ScenePoint(xUnits: 80, yUnits: 146), unit: 9.5),
                TourCamera(focus: ScenePoint(xUnits: 81, yUnits: 118), unit: 9.5)
            ],
            stageDelays: [2.6, 2.0]
        ),
        TourStop(
            eyebrow: "Your garden is waiting", title: "Ready to grow your own garden?",
            detail: "Tell us about your space and we’ll plant the first seeds together.",
            cameras: [TourCamera(focus: ScenePoint(xUnits: 50, yUnits: 80), unit: 5.63)], stageDelays: []
        )
    ]
}

// MARK: - Tour

/// Four features shown on one continuous garden, the camera gliding between them.
struct FeatureTourView: View {
    let navigation: SetupNavigation

    @State private var stopIndex = 0
    @State private var stage = 0

    private var stop: TourStop { TourContent.stops[stopIndex] }
    private var isLast: Bool { stopIndex == TourContent.stops.count - 1 }
    private var camera: TourCamera { stop.cameras[min(stage, stop.cameras.count - 1)] }

    var body: some View {
        ZStack {
            SetupGardenHeader(
                focus: camera.focus,
                unit: camera.unit,
                plants: tourPlants,
                showsGardener: false
            ) { viewport, time in
                TourOverlays(stopIndex: stopIndex, stage: stage, viewport: viewport, time: time)
            }
            .ignoresSafeArea()
            VStack(spacing: 0) {
                LinearGradient(colors: [GardenPalette.skyTop.opacity(0.9), .clear], startPoint: .top, endPoint: .bottom)
                    .frame(height: 130)
                Spacer()
                LinearGradient(
                    gradient: Gradient(stops: [
                        Gradient.Stop(color: GardenPalette.canvas.opacity(0), location: 0),
                        Gradient.Stop(color: GardenPalette.canvas.opacity(0.94), location: 0.34),
                        Gradient.Stop(color: GardenPalette.canvas, location: 0.55)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 330)
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
            VStack(spacing: 0) {
                topBar
                Spacer()
                caption
            }
        }
        .background(GardenPalette.canvas)
        .toolbar(.hidden, for: .navigationBar)
        .gesture(
            DragGesture(minimumDistance: 30).onEnded { value in
                if value.translation.width < -40 {
                    move(to: stopIndex + 1)
                } else if value.translation.width > 40 {
                    move(to: stopIndex - 1)
                }
            }
        )
        .task(id: stopIndex) {
            await playStages()
        }
    }

    private var tourPlants: [GardenPlant] {
        let k5Health: PlantHealth = stopIndex < 1 || (stopIndex == 1 && stage < 2) ? .needsCare
            : (stopIndex == 1 && stage == 2 ? .recovering : .thriving)
        let lilyHealth: PlantHealth = stopIndex < 2 || (stopIndex == 2 && stage < 2) ? .needsCare
            : (stopIndex == 2 && stage == 2 ? .recovering : .thriving)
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
            HStack(spacing: 6) {
                ForEach(0..<4, id: \.self) { index in
                    Capsule()
                        .fill(index <= stopIndex ? GardenPalette.forest : GardenPalette.wood.opacity(0.22))
                        .frame(height: 4)
                }
            }
            .frame(width: 132)
            .accessibilityLabel("Feature \(min(stopIndex + 1, 4)) of 4")
            Spacer()
            Button {
                move(to: isLast ? 0 : TourContent.stops.count - 1)
            } label: {
                HStack(spacing: 5) {
                    if isLast {
                        Image(systemName: "arrow.counterclockwise")
                    }
                    Text(isLast ? "Replay" : "Skip")
                }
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

    private var caption: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(stop.eyebrow)
                .gardenEyebrow()
            Text(stop.title)
                .font(GardenFont.rounded(30))
                .foregroundStyle(GardenPalette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(stop.detail)
                .font(.system(size: 15))
                .foregroundStyle(GardenPalette.inkSecondary)
                .frame(minHeight: 42, alignment: .top)
            if stopIndex == 3 {
                Label("Only tested recipes. Never random mixes.", systemImage: "checkmark.shield")
                    .font(.system(size: 13))
                    .foregroundStyle(GardenPalette.careInk)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color(gardenHex: 0xF7E7BF)))
            }
            HStack(spacing: 10) {
                if stopIndex > 0 && !isLast {
                    GardenCircleButton(systemImage: "chevron.left", isFilled: false, label: "Previous") {
                        move(to: stopIndex - 1)
                    }
                    .frame(width: 56, height: 56)
                }
                Button(isLast ? "Get started" : "Next") {
                    if isLast {
                        navigation.push(.begin)
                    } else {
                        move(to: stopIndex + 1)
                    }
                }
                .buttonStyle(SetupButtonStyle())
            }
            .padding(.top, 8)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 8)
        .id(stopIndex)
        .transition(.opacity)
        .animation(.easeInOut(duration: 0.35), value: stopIndex)
    }

    private func move(to index: Int) {
        let clamped = max(0, min(TourContent.stops.count - 1, index))
        guard clamped != stopIndex else {
            return
        }
        withAnimation(.easeInOut(duration: 1.3)) {
            stopIndex = clamped
            stage = 0
        }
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
    }
}
