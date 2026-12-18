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
                    .contentShape(Rectangle())
                    .onTapGesture {
                        PlantPotKeyboard.dismiss()
                    }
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
        .scrollDismissesKeyboard(.interactively)
        if headerHeight > 0 {
            scroll.fertiliserSheet()
        } else {
            scroll
        }
    }

    private var topBar: some View {
        HStack {
            if let onBack {
                PlantPotBackButton(action: onBack)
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
        self.init(
            onBack: onBack,
            step: step,
            headerHeight: 0,
            contentTop: contentTop,
            header: { EmptyView() },
            content: { content() },
            actions: { actions() }
        )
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
    /// Matches My Garden by default: stations beside the cottage and extra beds for larger gardens.
    var arrangement: GardenArrangement = .expandable
    /// The illustrated pots by the cottage. Turn off where the scene shows only the user's own plants.
    var decorPots = true
    /// Drawn in scene space. Receives the viewport the scene is drawn in and the clock.
    @ViewBuilder var extras: (GardenViewport, Double) -> Extras

    var body: some View {
        GeometryReader { proxy in
            let viewport = GardenViewport(
                size: proxy.size,
                focus: focus,
                referenceUnit: unit,
                extraRows: arrangement == .expandable ? GardenSlots.extraRows(for: plants) : 0
            )
            ZStack(alignment: .topLeading) {
                GardenSkyBackdrop()
                    .frame(width: proxy.size.width, height: proxy.size.height)
                GardenSceneView(
                    viewport: viewport,
                    plants: plants,
                    layers: GardenSceneLayers(decorPots: decorPots, gardener: showsGardener, arrangement: arrangement)
                ) { drawn, time in
                    extras(drawn, time)
                }
                .allowsHitTesting(false)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }
}

extension SetupGardenHeader where Extras == EmptyView {
    init(focus: ScenePoint, unit: CGFloat, plants: [GardenPlant] = [], decorPots: Bool = true) {
        self.init(focus: focus, unit: unit, plants: plants, decorPots: decorPots) { _, _ in
            EmptyView()
        }
    }
}

// MARK: - Logo

/// The Plant Pot brand mark from `PlantLogo` in the asset catalog.
struct LogoMark: View {
    var size: CGFloat = 44

    var body: some View {
        Image("PlantLogo")
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityHidden(true)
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

// MARK: - Previews

#Preview("Setup scaffold") {
    SetupScaffold(
        onBack: {},
        step: 2,
        contentTop: 80,
        content: {
            Wordmark()
            Text("Preview content")
                .foregroundStyle(GardenPalette.ink)
        },
        actions: {
            Button("Continue") {}
                .buttonStyle(SetupButtonStyle())
        }
    )
}
