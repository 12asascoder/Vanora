import SwiftUI

// MARK: - Scaffold

/// The common layout of setup screens: an optional garden header, a back button with step
/// progress, a cream sheet of content and a pinned action area.
struct SetupScaffold<Header: View, Content: View, Actions: View>: View {
    let onBack: (() -> Void)?
    var step: Int?
    /// Height of the garden illustration. Zero hides it.
    var headerHeight: CGFloat = 0
    /// Where the content starts, measured from the top of the screen.
    var contentTop: CGFloat = 112
    @ViewBuilder var header: () -> Header
    @ViewBuilder var content: () -> Content
    @ViewBuilder var actions: () -> Actions

    var body: some View {
        ZStack(alignment: .top) {
            GardenPalette.canvas.ignoresSafeArea()
            if headerHeight > 0 {
                header()
                    .frame(maxWidth: .infinity)
                    .frame(height: headerHeight)
                    .clipped()
                    .ignoresSafeArea(edges: .top)
                    .accessibilityHidden(true)
            }
            contentArea
                .padding(.top, contentTop)
                .ignoresSafeArea(edges: .top)
            topBar
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            FertiliserActionBar {
                actions()
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    @ViewBuilder private var contentArea: some View {
        let scroll = ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                content()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, headerHeight > 0 ? 26 : 0)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        if headerHeight > 0 {
            scroll.fertiliserSheet()
        } else {
            scroll
        }
    }

    private var topBar: some View {
        HStack {
            if let onBack {
                GardenCircleButton(systemImage: "chevron.left", isFilled: false, label: "Back", action: onBack)
            } else {
                Color.clear.frame(width: 44, height: 44)
            }
            Spacer()
            if let step {
                SetupStepDots(current: step)
            }
            Spacer()
            Color.clear.frame(width: 44, height: 44)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }
}

extension SetupScaffold where Header == EmptyView {
    init(
        onBack: (() -> Void)?,
        step: Int? = nil,
        contentTop: CGFloat = 112,
        @ViewBuilder content: @escaping () -> Content,
        @ViewBuilder actions: @escaping () -> Actions
    ) {
        self.init(onBack: onBack, step: step, headerHeight: 0, contentTop: contentTop) {
            EmptyView()
        } content: {
            content()
        } actions: {
            actions()
        }
    }
}

// MARK: - Garden header

/// A view of the garden from a chosen camera position, with optional extras on top.
struct SetupGardenHeader<Extras: View>: View {
    let focus: ScenePoint
    let unit: CGFloat
    var plants: [GardenPlant] = []
    /// Turn off when `extras` places its own gardener.
    var showsGardener = true
    /// Drawn in scene space. Receives the viewport the scene is drawn in and the clock.
    @ViewBuilder var extras: (GardenViewport, Double) -> Extras

    var body: some View {
        GeometryReader { proxy in
            let viewport = GardenViewport(size: proxy.size, focus: focus, referenceUnit: unit)
            ZStack(alignment: .topLeading) {
                GardenSkyBackdrop()
                GardenSceneView(
                    viewport: viewport,
                    plants: plants,
                    layers: GardenSceneLayers(gardener: showsGardener)
                ) { drawn, time in
                    extras(drawn, time)
                }
                .allowsHitTesting(false)
            }
        }
    }
}

extension SetupGardenHeader where Extras == EmptyView {
    init(focus: ScenePoint, unit: CGFloat, plants: [GardenPlant] = []) {
        self.init(focus: focus, unit: unit, plants: plants) { _, _ in
            EmptyView()
        }
    }
}

// MARK: - Logo

/// The app mark: a white sprout on a green rounded square.
struct LogoMark: View {
    var size: CGFloat = 44

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.27, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(gardenHex: 0x4E7F42), GardenPalette.forest],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            SproutGlyph()
                .fill(GardenPalette.surface)
                .padding(size * 0.2)
        }
        .frame(width: size, height: size)
        .shadow(color: GardenPalette.forest.opacity(0.3), radius: size * 0.12, y: size * 0.08)
        .accessibilityHidden(true)
    }
}

/// Two leaves on a stem.
struct SproutGlyph: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        let width = rect.width
        let height = rect.height
        var path = Path()
        path.addRoundedRect(
            in: CGRect(
                x: rect.midX - width * 0.045,
                y: rect.minY + height * 0.42,
                width: width * 0.09,
                height: height * 0.58
            ),
            cornerSize: CGSize(width: width * 0.045, height: width * 0.045)
        )
        path.move(to: CGPoint(x: rect.midX, y: rect.minY + height * 0.5))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX + width * 0.05, y: rect.minY + height * 0.18),
            control: CGPoint(x: rect.minX + width * 0.1, y: rect.minY + height * 0.55)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.midX, y: rect.minY + height * 0.5),
            control: CGPoint(x: rect.midX - width * 0.02, y: rect.minY + height * 0.12)
        )
        path.move(to: CGPoint(x: rect.midX, y: rect.minY + height * 0.44))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX - width * 0.02, y: rect.minY + height * 0.06),
            control: CGPoint(x: rect.maxX - width * 0.02, y: rect.minY + height * 0.5)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.midX, y: rect.minY + height * 0.44),
            control: CGPoint(x: rect.midX + width * 0.04, y: rect.minY + height * 0.02)
        )
        return path
    }
}

/// "Plant Pot" in the brand's rounded type.
struct Wordmark: View {
    var size: CGFloat = 34

    var body: some View {
        Text("Plant Pot")
            .font(GardenFont.rounded(size, weight: .black))
            .foregroundStyle(GardenPalette.forest)
    }
}
