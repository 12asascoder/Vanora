import SwiftUI

// MARK: - Recipe art

/// A recipe's illustration: a labelled jar with floating ingredients, or a single scene.
struct RecipeArtView: View {
    let art: RecipeArt

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isSwaying = false

    var body: some View {
        GeometryReader { proxy in
            switch art {
            case let .jar(asset, label, ingredient, pairs):
                jarComposition(size: proxy.size, asset: asset, label: label, ingredient: ingredient, pairs: pairs)
            case let .scene(asset):
                Image(asset)
                    .resizable()
                    .scaledToFit()
                    .padding(.horizontal, proxy.size.width * 0.12)
                    .padding(.top, proxy.size.height * 0.10)
                    .padding(.bottom, proxy.size.height * 0.04)
                    .frame(width: proxy.size.width, height: proxy.size.height)
                    .offset(y: isSwaying ? -2 : 2)
            }
        }
        .onAppear {
            guard !reduceMotion else {
                return
            }
            withAnimation(.easeInOut(duration: 2.6).repeatForever(autoreverses: true)) {
                isSwaying = true
            }
        }
        .accessibilityHidden(true)
    }

    private func jarComposition(
        size: CGSize,
        asset: String,
        label: String,
        ingredient: String,
        pairs: Bool
    ) -> some View {
        let jarWidth = min(size.width * 0.42, 110)
        let jarHeight = jarWidth * 1.25
        let leafSide = min(size.width * 0.26, 64)
        return ZStack(alignment: .topLeading) {
            RecipeJarView(asset: asset, label: label, width: jarWidth)
                .position(x: size.width / 2, y: size.height * 0.94 - jarHeight / 2)
            Image(ingredient)
                .resizable()
                .frame(width: leafSide, height: leafSide)
                .rotationEffect(.degrees(isSwaying ? 6 : -6))
                .position(x: size.width * 0.08 + leafSide / 2, y: size.height * 0.18 + leafSide / 2)
            if pairs {
                Image(ingredient)
                    .resizable()
                    .frame(width: leafSide, height: leafSide)
                    .rotationEffect(.degrees(isSwaying ? -5 : 5))
                    .position(x: size.width * 0.92 - leafSide / 2, y: size.height * 0.12 + leafSide / 2)
            }
        }
    }
}

/// A glass jar of finished feed with its paper label.
struct RecipeJarView: View {
    let asset: String
    let label: String
    let width: CGFloat

    var body: some View {
        Image(asset)
            .resizable()
            .frame(width: width, height: width * 1.25)
            .overlay(alignment: .topLeading) {
                Text(label)
                    .font(GardenFont.rounded(width * 8.5 / 96, weight: .heavy))
                    .foregroundStyle(Color(gardenHex: 0x4A3B2A))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(width: width * 34 / 96, height: width * 22 / 96 * 1.25)
                    .position(x: width / 2, y: width * 1.25 * 77 / 120)
            }
    }
}

/// Soft diagonal wash behind a recipe's art.
struct RecipeBackdrop: View {
    let tint: UInt32

    var body: some View {
        LinearGradient(
            colors: [Color(gardenHex: tint), GardenPalette.canvas],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Top bar

/// Back button, optional centre content and an optional trailing button.
struct FertiliserTopBar<Center: View, Trailing: View>: View {
    let onBack: () -> Void
    @ViewBuilder let center: () -> Center
    @ViewBuilder let trailing: () -> Trailing

    var body: some View {
        HStack {
            GardenCircleButton(systemImage: "chevron.left", isFilled: false, label: "Back", action: onBack)
            Spacer(minLength: 8)
            center()
            Spacer(minLength: 8)
            trailing()
                .frame(minWidth: 44)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }
}

// MARK: - Sheet and action bar

extension View {
    /// The cream sheet that slides over an illustration.
    func fertiliserSheet() -> some View {
        background(
            UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28, style: .continuous)
                .fill(GardenPalette.canvas)
                .shadow(color: GardenPalette.shadow.opacity(0.22), radius: 15, y: -8)
                .ignoresSafeArea(edges: .bottom)
        )
    }
}

/// Pinned bottom area holding the screen's main button over a soft fade.
struct FertiliserActionBar<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: 6) {
            content()
        }
        .padding(.horizontal, 24)
        .padding(.top, 18)
        .padding(.bottom, 8)
        .background(alignment: .top) {
            LinearGradient(
                gradient: Gradient(stops: [
                    Gradient.Stop(color: GardenPalette.canvas.opacity(0), location: 0),
                    Gradient.Stop(color: GardenPalette.canvas, location: 0.28)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea(edges: .bottom)
        }
    }
}

/// Full-width main button.
struct FertiliserPrimaryButtonStyle: ButtonStyle {
    var isProminent = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(isProminent ? GardenPalette.surface : GardenPalette.forest)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(isProminent ? GardenPalette.forest : GardenPalette.sageSoft)
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - Mixing badge

/// The fertiliser jar symbol floating over the spot where the batch is mixing,
/// with a ring that fills as the batch progresses.
struct MixBadge: View {
    let progress: Double
    let label: String
    var diameter: CGFloat = 56

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isGlowing = false

    var body: some View {
        VStack(spacing: 5) {
            ZStack {
                Circle()
                    .fill(GardenPalette.surface.opacity(0.85))
                Circle()
                    .trim(from: 0, to: max(0.001, min(progress, 1)))
                    .stroke(GardenPalette.forest, style: StrokeStyle(lineWidth: diameter * 0.1, lineCap: .butt))
                    .rotationEffect(.degrees(-90))
                    .padding(diameter * 0.05)
                Circle()
                    .fill(GardenPalette.surface)
                    .padding(diameter * 0.1)
                JarGlyph()
                    .stroke(GardenPalette.forest, style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
                    .frame(width: diameter * 0.38, height: diameter * 0.38)
            }
            .frame(width: diameter, height: diameter)
            .background(
                Circle()
                    .fill(GardenPalette.forest.opacity(isGlowing ? 0 : 0.3))
                    .scaleEffect(isGlowing ? 1.45 : 1)
            )
            .shadow(color: GardenPalette.shadow.opacity(0.3), radius: 8, y: 6)
            Text(label)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(GardenPalette.ink)
                .padding(.horizontal, 9)
                .padding(.vertical, 3)
                .background(Capsule().fill(GardenPalette.surface))
                .shadow(color: GardenPalette.shadow.opacity(0.2), radius: 4, y: 2)
                .contentTransition(.numericText())
        }
        .fixedSize()
        .onAppear {
            guard !reduceMotion else {
                return
            }
            withAnimation(.easeOut(duration: 2).repeatForever(autoreverses: false)) {
                isGlowing = true
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
    }
}

/// Outline of a fertiliser jar, drawn on a 24 × 24 grid like an SF Symbol.
struct JarGlyph: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        let scale = min(rect.width, rect.height) / 24
        func point(_ gridX: CGFloat, _ gridY: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + gridX * scale, y: rect.minY + gridY * scale)
        }
        var path = Path()
        path.move(to: point(8, 4))
        path.addLine(to: point(16, 4))
        path.move(to: point(8.5, 4))
        path.addLine(to: point(8.5, 6.2))
        path.addQuadCurve(to: point(5.5, 11), control: point(5.5, 7.6))
        path.addLine(to: point(5.5, 18.5))
        path.addQuadCurve(to: point(8, 21), control: point(5.5, 21))
        path.addLine(to: point(16, 21))
        path.addQuadCurve(to: point(18.5, 18.5), control: point(18.5, 21))
        path.addLine(to: point(18.5, 11))
        path.addQuadCurve(to: point(15.5, 6.2), control: point(18.5, 7.6))
        path.addLine(to: point(15.5, 4))
        path.move(to: point(5.5, 13))
        path.addLine(to: point(18.5, 13))
        return path
    }
}

// MARK: - Flow layout

/// Lays chips out in rows, wrapping onto the next row when they run out of room.
struct GardenFlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        let frames = arrange(subviews: subviews, maxWidth: maxWidth)
        let width = frames.map(\.maxX).max() ?? 0
        let height = frames.map(\.maxY).max() ?? 0
        return CGSize(width: proposal.width ?? width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
        let frames = arrange(subviews: subviews, maxWidth: bounds.width)
        for (subview, frame) in zip(subviews, frames) {
            subview.place(
                at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
                proposal: ProposedViewSize(frame.size)
            )
        }
    }

    private func arrange(subviews: Subviews, maxWidth: CGFloat) -> [CGRect] {
        var frames: [CGRect] = []
        var cursor = CGPoint.zero
        var rowHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if cursor.x > 0 && cursor.x + size.width > maxWidth {
                cursor.x = 0
                cursor.y += rowHeight + spacing
                rowHeight = 0
            }
            frames.append(CGRect(origin: cursor, size: size))
            cursor.x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return frames
    }
}

// MARK: - Previews

#Preview("Recipe art") {
    RecipeArtView(art: PreviewFixtures.recipe.art)
        .frame(width: 240, height: 200)
}

#Preview("Jar") {
    RecipeJarView(asset: "jar-banana", label: "Banana tea", width: 120)
        .padding()
}

#Preview("Backdrop") {
    RecipeBackdrop(tint: PreviewFixtures.recipe.tint)
        .frame(height: 200)
}

#Preview("Top bar") {
    FertiliserTopBar(
        onBack: {},
        center: { Text("Banana peel tea") },
        trailing: { GardenCircleButton(systemImage: "heart", isFilled: false, label: "Save", action: {}) }
    )
}

#Preview("Action bar") {
    VStack {
        Spacer()
        FertiliserActionBar {
            Button("Start making", action: {})
                .buttonStyle(FertiliserPrimaryButtonStyle())
        }
    }
}

#Preview("Mix badge") {
    MixBadge(progress: 0.6, label: "2 batches")
        .padding()
}
