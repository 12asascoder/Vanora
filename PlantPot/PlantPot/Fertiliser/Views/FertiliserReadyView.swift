import SwiftUI

// MARK: - Batch ready

/// The finished batch and exactly how to use it.
struct FertiliserReadyView: View {
    let recipe: FertiliserRecipe
    @Binding var path: [FertiliserRoute]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hasAppeared = false

    var body: some View {
        ZStack(alignment: .top) {
            hero
            content
                .padding(.top, 300)
                .ignoresSafeArea(edges: .top)
            VStack(spacing: 0) {
                FertiliserTopBar(onBack: backToFertiliser) {
                    EmptyView()
                } trailing: {
                    Color.clear.frame(width: 44, height: 44)
                }
                Spacer(minLength: 0)
            }
        }
        .background(GardenPalette.canvas.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) {
            FertiliserActionBar {
                Button("Back to fertiliser", action: backToFertiliser)
                    .buttonStyle(FertiliserPrimaryButtonStyle())
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.65)) {
                hasAppeared = true
            }
        }
    }

    private var hero: some View {
        ZStack {
            RadialGradient(
                gradient: Gradient(colors: [
                    Color(gardenHex: 0xFFF7DD),
                    GardenPalette.sunSoft,
                    Color(gardenHex: 0xEED9A0)
                ]),
                center: UnitPoint(x: 0.5, y: 0.55),
                startRadius: 0,
                endRadius: 320
            )
            finishedArt
                .scaleEffect(hasAppeared ? 1 : 0.7)
                .opacity(hasAppeared ? 1 : 0)
                .padding(.top, 50)
            ReadySparkles(isActive: !reduceMotion)
        }
        .frame(height: 330)
        .ignoresSafeArea(edges: .top)
        .accessibilityHidden(true)
    }

    @ViewBuilder private var finishedArt: some View {
        switch recipe.art {
        case let .jar(asset, label, _, _):
            RecipeJarView(asset: asset, label: label, width: 150)
        case let .scene(asset):
            Image(asset)
                .resizable()
                .scaledToFit()
                .frame(width: 220)
        }
    }

    private var content: some View {
        VStack(spacing: 28) {
            VStack(spacing: 8) {
                Text("Your \(recipe.name.lowercased()) is ready")
                    .font(GardenFont.rounded(28))
                    .foregroundStyle(GardenPalette.ink)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                Text(recipe.readyNote)
                    .font(.system(size: 15))
                    .foregroundStyle(GardenPalette.inkSecondary)
                    .multilineTextAlignment(.center)
            }
            VStack(alignment: .leading, spacing: 18) {
                ForEach(recipe.usage, id: \.self) { usage in
                    HStack(spacing: 14) {
                        Image(systemName: usage.symbol)
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(GardenPalette.forest)
                            .frame(width: 40, height: 40)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(GardenPalette.sageSoft)
                            )
                        Text(usage.text)
                            .font(.system(size: 17))
                            .foregroundStyle(GardenPalette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 24)
        .padding(.top, 32)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .fertiliserSheet()
    }

    private func backToFertiliser() {
        path.removeAll()
    }
}

/// Four twinkles around the finished jar.
struct ReadySparkles: View {
    let isActive: Bool

    @State private var isLit = false

    private static let spots = [
        UnitPoint(x: 0.22, y: 0.34),
        UnitPoint(x: 0.72, y: 0.28),
        UnitPoint(x: 0.30, y: 0.70),
        UnitPoint(x: 0.68, y: 0.66)
    ]

    var body: some View {
        GeometryReader { proxy in
            ForEach(Array(Self.spots.enumerated()), id: \.offset) { index, spot in
                Circle()
                    .fill(
                        RadialGradient(
                            gradient: Gradient(colors: [.white, GardenPalette.sunlight.opacity(0.9), .clear]),
                            center: .center,
                            startRadius: 0,
                            endRadius: 9
                        )
                    )
                    .frame(width: 18, height: 18)
                    .scaleEffect(isLit ? 1.2 : 0.4)
                    .opacity(isLit ? 1 : 0.1)
                    .animation(
                        .easeInOut(duration: 0.9).repeatForever(autoreverses: true).delay(Double(index) * 0.37),
                        value: isLit
                    )
                    .position(x: proxy.size.width * spot.x, y: proxy.size.height * spot.y)
            }
        }
        .onAppear {
            isLit = isActive
        }
    }
}

// MARK: - Previews

#Preview("Ready") {
    @Previewable @State var path: [FertiliserRoute] = []
    NavigationStack {
        FertiliserReadyView(recipe: PreviewFixtures.recipe, path: $path)
    }
}

#Preview("Sparkles") {
    ReadySparkles(isActive: true)
        .frame(width: 240, height: 240)
        .background(GardenPalette.canvas)
}
