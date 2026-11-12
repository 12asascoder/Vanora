import SwiftUI

/// "Plants that will love it here": suggestions for the user's goals, spaces and city.
/// Adding a plant plants it in the garden straight away; bookmarking saves it to the wishlist.
struct RecommendationsView: View {
    let app: AppModel
    let navigation: SetupNavigation

    @State private var isLoading = true
    @State private var toast: String?
    @State private var toastTask: Task<Void, Never>?

    private var addedCount: Int {
        app.recommendations.filter { app.isInGarden(catalogID: $0.id) }.count
    }

    var body: some View {
        SetupScaffold(onBack: navigation.back, step: 3, headerHeight: 210, contentTop: 180) {
            ZStack(alignment: .topLeading) {
                SetupGardenHeader(focus: ScenePoint(xUnits: 50, yUnits: 92), unit: 4.6, plants: app.plants)
                Label(
                    "\(app.plants.count) \(app.plants.count == 1 ? "plant" : "plants") in your garden",
                    systemImage: "leaf"
                )
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(GardenPalette.ink)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 7)
                    .background(Capsule().fill(GardenPalette.surface.opacity(0.94)))
                    .contentTransition(.numericText())
                    .padding(.leading, 20)
                    .padding(.top, 128)
            }
        } content: {
            if isLoading {
                loading
            } else {
                list
            }
        } actions: {
            if !isLoading {
                Button(addedCount == 0 ? "Add at least one plant" : "See my garden") {
                    navigation.finish(true)
                }
                .buttonStyle(SetupButtonStyle())
                .disabled(app.plants.isEmpty)
            }
        }
        .overlay(alignment: .bottom) {
            if let toast {
                SetupNotice(symbol: "checkmark", text: Text(toast), tone: .success)
                    .shadow(color: GardenPalette.shadow.opacity(0.18), radius: 12, y: 10)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 110)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: toast)
        .task {
            try? await Task.sleep(for: .seconds(1.6))
            withAnimation(.easeInOut(duration: 0.35)) {
                isLoading = false
            }
        }
    }

    private var loading: some View {
        VStack(spacing: 16) {
            ProgressView()
                .controlSize(.large)
                .tint(GardenPalette.forest)
            Text("Finding plants for \(app.profile.cityName)…")
                .font(GardenFont.rounded(19))
                .foregroundStyle(GardenPalette.ink)
            Text("Matching your goals, \(app.defaultPlacement.title.lowercased()) sun and this week’s weather.")
                .font(.system(size: 15))
                .foregroundStyle(GardenPalette.inkSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 70)
    }

    @ViewBuilder private var list: some View {
        Text("For your \(app.defaultPlacement.title.lowercased()) in \(app.profile.cityName)")
            .gardenEyebrow()
        Text("Plants that will love it here")
            .font(GardenFont.rounded(22))
            .foregroundStyle(GardenPalette.ink)
        Text("Bookmark to save for later. Add to put it in your garden now.")
            .font(.system(size: 13))
            .foregroundStyle(GardenPalette.inkSecondary)
        ForEach(app.recommendations) { suggestion in
            RecommendationCard(
                recommendation: suggestion,
                isAdded: app.isInGarden(catalogID: suggestion.id),
                isSaved: app.isWishlisted(suggestion.id),
                onAdd: { toggleAdded(suggestion.plant) },
                onSave: { toggleSaved(suggestion.plant) }
            )
        }
    }

    private func toggleAdded(_ plant: CatalogPlant) {
        if app.isInGarden(catalogID: plant.id) {
            app.removeLatestPlant(catalogID: plant.id)
            flash("\(plant.name) removed from your garden")
        } else if app.addPlant(plant, placement: app.defaultPlacement) != nil {
            flash("\(plant.name) planted in your garden")
        } else {
            flash("Your garden is full. Remove a plant to make room.")
        }
    }

    private func toggleSaved(_ plant: CatalogPlant) {
        let wasSaved = app.isWishlisted(plant.id)
        app.toggleWishlist(plant.id)
        flash(wasSaved ? "Removed from wishlist" : "\(plant.name) saved to your wishlist")
    }

    private func flash(_ text: String) {
        toastTask?.cancel()
        toast = text
        toastTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(1.8))
            if !Task.isCancelled {
                toast = nil
            }
        }
    }
}

/// One suggested plant: why it suits, care tags, fit score, bookmark and add.
struct RecommendationCard: View {
    let recommendation: Recommendation
    let isAdded: Bool
    let isSaved: Bool
    let onAdd: () -> Void
    let onSave: () -> Void

    private var plant: CatalogPlant { recommendation.plant }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                GardenPlantThumbnail(artName: plant.artName, side: 76)
                    .overlay(alignment: .topLeading) {
                        saveButton
                        .accessibilityLabel(isSaved ? "Remove from wishlist" : "Save to wishlist")
                    }
                nameBlock
                Spacer(minLength: 4)
                FitRing(percent: recommendation.fit)
            }
            GardenFlowLayout(spacing: 6) {
                ForEach(plant.careTags, id: \.self) { tag in
                    pill(tag, fill: GardenPalette.sunken, ink: GardenPalette.inkSecondary)
                }
                pill(plant.difficulty, fill: GardenPalette.okSoft, ink: GardenPalette.okInk)
            }
            HStack {
                Spacer()
                Button(action: onAdd) {
                    Text(isAdded ? "✓ Added" : "Add")
                        .frame(width: 112)
                }
                .buttonStyle(GardenCardButtonStyle(isProminent: true))
                .fixedSize()
                .accessibilityLabel(isAdded ? "\(plant.name) added. Tap to remove" : "Add \(plant.name) to my garden")
            }
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(GardenPalette.surface))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(GardenPalette.border, lineWidth: 1)
        )
    }

    private func pill(_ text: String, fill: Color, ink: Color) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(ink)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Capsule().fill(fill))
    }

    private var nameBlock: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(plant.name)
                .font(GardenFont.rounded(17))
                .foregroundStyle(GardenPalette.ink)
            Text(plant.careLine)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(GardenPalette.inkTertiary)
            Text(plant.reason)
                .font(.system(size: 13))
                .foregroundStyle(GardenPalette.inkSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var saveButton: some View {
        Button(action: onSave) {
            Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(GardenPalette.forest)
                .frame(width: 34, height: 34)
                .background(Circle().fill(GardenPalette.surface))
                .overlay(Circle().strokeBorder(GardenPalette.border, lineWidth: 1))
                .shadow(color: GardenPalette.shadow.opacity(0.15), radius: 4, y: 3)
        }
        .buttonStyle(GardenPressStyle())
        .offset(x: -6, y: -6)
    }
}

/// A ring showing how well a plant suits the user.
struct FitRing: View {
    let percent: Int

    var body: some View {
        VStack(spacing: 2) {
            ZStack {
                Circle()
                    .stroke(GardenPalette.sageSoft, lineWidth: 4)
                Circle()
                    .trim(from: 0, to: CGFloat(percent) / 100)
                    .stroke(GardenPalette.forest, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text("\(percent)%")
                    .font(GardenFont.rounded(11, weight: .heavy))
                    .foregroundStyle(GardenPalette.ink)
            }
            .frame(width: 44, height: 44)
            Text("Suits you")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(GardenPalette.okInk)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(percent) percent suitable")
    }
}

// MARK: - Previews
#Preview("Recommendations") {
    RecommendationsView(app: .previewWithPlants(), navigation: .preview)
}
