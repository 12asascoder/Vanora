import SwiftUI

/// "Plants that will love it here": suggestions for the user's goals, spaces and city.
/// Adding a plant plants it in the garden straight away; bookmarking saves it to the wishlist.
struct RecommendationsView: View {
    let app: AppModel
    let navigation: SetupNavigation

    @State private var isLoading = true
    @State private var toast: String?
    @State private var toastTask: Task<Void, Never>?
    @State private var pendingWaterAsk: GardenPlant?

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
        .alert(
            pendingWaterAsk.map { "Did you water \($0.name) today?" } ?? "Did you water it today?",
            isPresented: Binding(
                get: { pendingWaterAsk != nil },
                set: { if !$0 { pendingWaterAsk = nil } }
            )
        ) {
            Button("Yes, I watered it") {
                if let plant = pendingWaterAsk {
                    app.confirmAddedPlantWatering(plantID: plant.id, wateredToday: true)
                    flash("\(plant.name) watered · streak updated")
                }
                pendingWaterAsk = nil
            }
            Button("Not yet") {
                if let plant = pendingWaterAsk {
                    app.confirmAddedPlantWatering(plantID: plant.id, wateredToday: false)
                    flash("\(plant.name) still needs water today")
                }
                pendingWaterAsk = nil
            }
        } message: {
            Text("This updates today’s care task and your streak.")
        }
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
        } else if let added = app.addPlant(plant, placement: app.defaultPlacement) {
            flash("\(plant.name) planted in your garden")
            pendingWaterAsk = added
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

/// One suggested plant: art, name, one reason, fit, bookmark and a single primary action.
struct RecommendationCard: View {
    let recommendation: Recommendation
    let isAdded: Bool
    let isSaved: Bool
    let onAdd: () -> Void
    let onSave: () -> Void

    private var plant: CatalogPlant { recommendation.plant }

    private var reasonText: String {
        let text = recommendation.reason.trimmingCharacters(in: .whitespacesAndNewlines)
        return text.isEmpty ? plant.careLine : text
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            GardenPlantThumbnail(artName: plant.artName, side: 72)
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top, spacing: 8) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(plant.name)
                            .font(GardenFont.rounded(17))
                            .foregroundStyle(GardenPalette.ink)
                        Text(reasonText)
                            .font(.system(size: 13))
                            .foregroundStyle(GardenPalette.inkSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                        if let warning = recommendation.warnings.first {
                            Text(warning)
                                .font(.system(size: 11))
                                .foregroundStyle(GardenPalette.careInk)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    Spacer(minLength: 4)
                    FitRing(percent: recommendation.fit)
                }
                HStack(spacing: 8) {
                    Button(action: onSave) {
                        Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(GardenPalette.forest)
                            .frame(width: 44, height: 44)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(GardenPalette.sageSoft.opacity(0.55))
                            )
                    }
                    .buttonStyle(GardenPressStyle())
                    .accessibilityLabel(isSaved ? "Remove from wishlist" : "Save to wishlist")
                    Button(action: onAdd) {
                        Text(isAdded ? "Added" : "Add to garden")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(GardenCardButtonStyle(isProminent: true, height: 44))
                    .accessibilityLabel(
                        isAdded ? "\(plant.name) added. Tap to remove" : "Add \(plant.name) to my garden"
                    )
                }
            }
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(GardenPalette.surface))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(GardenPalette.border, lineWidth: 1)
        )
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
