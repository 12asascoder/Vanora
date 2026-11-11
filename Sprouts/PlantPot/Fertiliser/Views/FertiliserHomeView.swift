import SwiftUI

// MARK: - Fertiliser home

/// The compost corner: live batches and a row of tested recipes to explore.
struct FertiliserHomeView: View {
    let store: FertiliserStore
    @Binding var path: [FertiliserRoute]
    /// Space kept free at the bottom for the tab bar.
    var bottomClearance: CGFloat = 110

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .topLeading) {
                FertiliserHomeHero(width: proxy.size.width, batchCount: store.activeBatches.count)
                Text("Fertiliser")
                    .font(GardenFont.rounded(28))
                    .foregroundStyle(GardenPalette.ink)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.leading, 20)
                    .padding(.top, 64)
                sheet
                    .padding(.top, 252)
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
        }
        .ignoresSafeArea()
        .background(GardenPalette.canvas)
        .toolbar(.hidden, for: .navigationBar)
    }

    private var sheet: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Active batches")
                    .font(GardenFont.rounded(19))
                    .foregroundStyle(GardenPalette.ink)
                    .padding(.horizontal, 20)
                if store.activeBatches.isEmpty {
                    SetupNotice(
                        symbol: "leaf.arrow.triangle.circlepath",
                        text: Text("\(Text("No batches yet. ").bold())Pick a tested recipe below to start your first.")
                    )
                    .padding(.horizontal, 20)
                }
                ForEach(store.activeBatches) { batch in
                    if let recipe = store.recipe(batch.recipeID) {
                        Button {
                            path.append(.preparation(batch.id))
                        } label: {
                            FertiliserBatchCard(
                                recipe: recipe,
                                note: store.nextAction(for: batch),
                                isDue: store.isDue(batch),
                                progress: store.progress(of: batch)
                            )
                        }
                        .buttonStyle(GardenPressStyle())
                        .padding(.horizontal, 20)
                    }
                }
                exploreHeader
                    .padding(.top, 14)
                recipeRow
            }
            .padding(.top, 28)
            .padding(.bottom, bottomClearance)
            .reportsTabBarCollapse(threshold: 64)
        }
        .fertiliserSheet()
    }

    private var exploreHeader: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("Explore recipes")
                .font(GardenFont.rounded(19))
                .foregroundStyle(GardenPalette.ink)
            Spacer()
            Button("See all") {
                path.append(.explore)
            }
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(GardenPalette.forest)
        }
        .padding(.horizontal, 20)
    }

    private var recipeRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 12) {
                ForEach(store.recipes.prefix(6)) { recipe in
                    Button {
                        path.append(.recipe(recipe.id))
                    } label: {
                        FertiliserMiniRecipeCard(recipe: recipe)
                    }
                    .buttonStyle(GardenPressStyle())
                }
            }
            .scrollTargetLayout()
            .padding(.horizontal, 20)
            .padding(.vertical, 2)
        }
        .scrollTargetBehavior(.viewAligned)
    }
}

// MARK: - Hero

/// The compost corner up close: the gardener tossing scraps in while the batches mix.
struct FertiliserHomeHero: View {
    let width: CGFloat
    let batchCount: Int

    var body: some View {
        let viewport = GardenViewport(
            size: CGSize(width: width, height: 290),
            focus: ScenePoint(xUnits: 78, yUnits: 128),
            referenceUnit: 9.5
        )
        ZStack(alignment: .topLeading) {
            GardenSkyBackdrop()
            GardenSceneView(viewport: viewport, layers: GardenSceneLayers(gardener: false)) { drawn, time in
                GardenGardenerView(
                    viewport: drawn,
                    time: time,
                    asset: "garden-gardener-basket",
                    origin: ScenePoint(xUnits: 59.5, yUnits: 127.6)
                )
                TossedScraps(viewport: drawn, time: time, origin: ScenePoint(xUnits: 66.6, yUnits: 133.2))
                MixBadge(
                    progress: 0.58,
                    label: batchCount == 1 ? "1 batch" : "\(batchCount) batches",
                    diameter: drawn.length(5.2) * drawn.magnification
                )
                .gardenPinned(topCenter: drawn.worldPoint(ScenePoint(xUnits: 85, yUnits: 116)))
            }
            .allowsHitTesting(false)
            RadialGradient(
                gradient: Gradient(colors: [GardenPalette.skyTop.opacity(0.97), GardenPalette.skyTop.opacity(0)]),
                center: .topLeading,
                startRadius: 60,
                endRadius: 230
            )
            .frame(width: 260, height: 140)
        }
        .frame(width: width, height: 290)
        .clipped()
        .accessibilityHidden(true)
    }
}

// MARK: - Cards

/// A batch in progress: what it is, what to do next, and how far along it is.
struct FertiliserBatchCard: View {
    let recipe: FertiliserRecipe
    let note: String
    let isDue: Bool
    let progress: Double

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RecipeBackdrop(tint: recipe.tint)
                RecipeArtView(art: recipe.art)
                    .padding(-6)
            }
            .frame(width: 52, height: 52)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            VStack(alignment: .leading, spacing: 6) {
                Text(recipe.name)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(GardenPalette.ink)
                Text(note)
                    .font(.system(size: 13))
                    .foregroundStyle(isDue ? GardenPalette.careInk : GardenPalette.inkTertiary)
                FertiliserProgressBar(progress: progress)
                    .padding(.top, 2)
            }
        }
        .padding(.vertical, 14)
        .padding(.leading, 14)
        .padding(.trailing, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(GardenPalette.surface))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(GardenPalette.border, lineWidth: 1))
        .accessibilityElement(children: .combine)
        .accessibilityValue("\(Int(progress * 100)) percent done")
    }
}

/// Thin rounded progress bar.
struct FertiliserProgressBar: View {
    let progress: Double

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(GardenPalette.sunken)
                Capsule()
                    .fill(GardenPalette.forest)
                    .frame(width: proxy.size.width * max(0, min(progress, 1)))
            }
        }
        .frame(height: 8)
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: progress)
    }
}

/// Small recipe card for the home row.
struct FertiliserMiniRecipeCard: View {
    let recipe: FertiliserRecipe

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack {
                RecipeBackdrop(tint: recipe.tint)
                RecipeArtView(art: recipe.art)
            }
            .frame(height: 120)
            VStack(alignment: .leading, spacing: 2) {
                Text(recipe.name)
                    .font(GardenFont.rounded(16))
                    .foregroundStyle(GardenPalette.ink)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text(recipe.readyIn)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(GardenPalette.inkTertiary)
            }
            .padding(.horizontal, 14)
            .padding(.top, 12)
            .padding(.bottom, 14)
            Spacer(minLength: 0)
        }
        .frame(width: 168, height: 196)
        .background(GardenPalette.surface)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(GardenPalette.border, lineWidth: 1))
        .accessibilityElement(children: .combine)
    }
}
