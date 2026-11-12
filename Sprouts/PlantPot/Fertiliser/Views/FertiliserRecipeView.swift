import SwiftUI

// MARK: - Recipe

/// Everything to know before starting: notes, what you'll need and every step up front.
struct FertiliserRecipeView: View {
    let recipe: FertiliserRecipe
    let store: FertiliserStore
    @Binding var path: [FertiliserRoute]

    @State private var isSaved = false

    var body: some View {
        ZStack(alignment: .top) {
            hero
            content
                .padding(.top, 270)
                .ignoresSafeArea(edges: .top)
            VStack(spacing: 0) {
                FertiliserTopBar(onBack: goBack) {
                    EmptyView()
                } trailing: {
                    GardenCircleButton(
                        systemImage: isSaved ? "heart.fill" : "heart",
                        isFilled: false,
                        label: isSaved ? "Remove from saved" : "Save recipe",
                        action: toggleSaved
                    )
                }
                Spacer(minLength: 0)
            }
        }
        .background(GardenPalette.canvas.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) {
            FertiliserActionBar {
                Button("Start making", action: startMaking)
                    .buttonStyle(FertiliserPrimaryButtonStyle())
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var hero: some View {
        ZStack(alignment: .top) {
            RecipeBackdrop(tint: recipe.tint)
            RecipeArtView(art: recipe.art)
                .padding(.top, 96)
                .padding(.bottom, 30)
        }
        .frame(height: 300)
        .ignoresSafeArea(edges: .top)
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(recipe.typeLabel)
                        .gardenEyebrow()
                    Text(recipe.name)
                        .font(GardenFont.rounded(28))
                        .foregroundStyle(GardenPalette.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(recipe.summary)
                        .font(.system(size: 15))
                        .foregroundStyle(GardenPalette.inkSecondary)
                        .padding(.top, 4)
                }
                section(title: "Before you start") {
                    RecipeNotesCard(notes: recipe.notes)
                }
                section(title: "You’ll need") {
                    GardenFlowLayout(spacing: 8) {
                        ForEach(recipe.needs, id: \.self) { item in
                            Text(item)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(GardenPalette.ink)
                                .padding(.horizontal, 16)
                                .frame(height: 36)
                                .background(Capsule().fill(GardenPalette.surface))
                                .overlay(Capsule().stroke(GardenPalette.borderStrong, lineWidth: 1))
                        }
                    }
                }
                section(title: "Steps") {
                    RecipeStepList(steps: recipe.steps)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 28)
            .padding(.bottom, 32)
        }
        .fertiliserSheet()
    }

    private func section<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(GardenFont.rounded(19))
                .foregroundStyle(GardenPalette.ink)
            content()
        }
    }

    // MARK: - Intents

    private func goBack() {
        path.removeLast()
    }

    private func toggleSaved() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            isSaved.toggle()
        }
    }

    private func startMaking() {
        let batchID = store.startBatch(of: recipe)
        path.append(.preparation(batchID))
    }
}

// MARK: - Parts

/// The warm "Before you start" box.
struct RecipeNotesCard: View {
    let notes: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(notes, id: \.self) { note in
                HStack(alignment: .top, spacing: 10) {
                    Circle()
                        .fill(GardenPalette.wood)
                        .frame(width: 6, height: 6)
                        .padding(.top, 8)
                    Text(note)
                        .font(.system(size: 15))
                        .foregroundStyle(GardenPalette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(GardenPalette.sunSoft))
    }
}

/// Every step listed up front, numbered, with how long each takes.
struct RecipeStepList: View {
    let steps: [RecipeStep]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(Array(steps.enumerated()), id: \.element.id) { index, step in
                HStack(spacing: 14) {
                    Text("\(index + 1)")
                        .font(.system(size: 14, weight: .heavy))
                        .foregroundStyle(GardenPalette.forest)
                        .frame(width: 30, height: 30)
                        .background(Circle().fill(GardenPalette.sageSoft))
                    Text(step.title)
                        .font(.system(size: 15))
                        .foregroundStyle(GardenPalette.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(step.duration)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(GardenPalette.inkTertiary)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}

// MARK: - Previews
#Preview("Fertiliser recipe") {
    struct Host: View {
        @State private var path: [FertiliserRoute] = []
        @State private var store = FertiliserStore()
        var body: some View {
            FertiliserRecipeView(recipe: .kitchenCompost, store: store, path: $path)
        }
    }
    return Host()
}
