import SwiftUI

// MARK: - Wishlist

/// Plants bookmarked for later. "Add to garden" asks where it's kept, then plants it.
struct WishlistView: View {
    let app: AppModel
    @Binding var path: [ProfileRoute]
    let onAddPlant: (SetupMode) -> Void

    var body: some View {
        ProfilePage(title: "My wishlist", path: $path) {
            Text("Plants and recipes you bookmarked. Add one to your garden whenever you’re ready.")
                .font(.system(size: 15))
                .foregroundStyle(GardenPalette.inkSecondary)
            if app.wishlistPlants.isEmpty && app.fertiliser.savedRecipes.isEmpty {
                emptyState
            } else {
                ForEach(app.wishlistPlants) { plant in
                    row(plant)
                }
                ForEach(app.fertiliser.savedRecipes) { recipe in
                    recipeRow(recipe)
                }
                Button("Explore plants") {
                    onAddPlant(.addPlant)
                }
                .buttonStyle(SetupButtonStyle(kind: .secondary, height: 48))
                .padding(.top, 8)
            }
        }
    }

    private func row(_ plant: CatalogPlant) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                GardenPlantThumbnail(artName: plant.artName, side: 56)
                VStack(alignment: .leading, spacing: 2) {
                    Text(plant.name)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(GardenPalette.ink)
                    Text(plant.careLine)
                        .font(.system(size: 13))
                        .foregroundStyle(GardenPalette.inkSecondary)
                }
                Spacer(minLength: 0)
            }
            HStack(spacing: 10) {
                Button("Remove") {
                    withAnimation {
                        app.toggleWishlist(plant.id)
                    }
                }
                .buttonStyle(SetupButtonStyle(kind: .secondary, height: 48))
                Button("Add to garden") {
                    onAddPlant(.placement(catalogID: plant.id))
                }
                .buttonStyle(SetupButtonStyle(height: 48))
            }
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(GardenPalette.surface))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(GardenPalette.border, lineWidth: 1)
        )
    }

    private func recipeRow(_ recipe: FertiliserRecipe) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                RecipeArtView(art: recipe.art)
                    .frame(width: 56, height: 56)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color(gardenHex: recipe.tint))
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(recipe.name)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(GardenPalette.ink)
                    Text(recipe.typeLabel)
                        .font(.system(size: 13))
                        .foregroundStyle(GardenPalette.inkSecondary)
                }
                Spacer(minLength: 0)
            }
            HStack(spacing: 10) {
                Button("Remove") {
                    withAnimation {
                        app.fertiliser.toggleSavedRecipe(recipe.id)
                    }
                }
                .buttonStyle(SetupButtonStyle(kind: .secondary, height: 48))
                Button("Add to fertiliser") {
                    withAnimation {
                        _ = app.fertiliser.startBatch(of: recipe)
                        app.fertiliser.toggleSavedRecipe(recipe.id)
                    }
                }
                .buttonStyle(SetupButtonStyle(height: 48))
            }
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(GardenPalette.surface))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(GardenPalette.border, lineWidth: 1)
        )
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            GardenPlantThumbnail(artName: "plant-tulsi-healthy", side: 96)
                .clipShape(Circle())
            Text("Your wishlist is empty")
                .font(GardenFont.rounded(19))
                .foregroundStyle(GardenPalette.ink)
            Text("Tap the bookmark on any plant or recipe you discover and it will wait for you here.")
                .font(.system(size: 15))
                .foregroundStyle(GardenPalette.inkSecondary)
                .multilineTextAlignment(.center)
            Button("Explore plants") {
                onAddPlant(.addPlant)
            }
            .buttonStyle(SetupButtonStyle(height: 48))
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 50)
    }
}

// MARK: - Care reminders

/// One daily nudge, its time, and which kinds of care to include.
struct RemindersView: View {
    let app: AppModel
    @Binding var path: [ProfileRoute]

    var body: some View {
        @Bindable var app = app
        ProfilePage(title: "Care reminders", path: $path) {
            ProfileCard {
                ProfileToggleRow(
                    symbol: "bell", title: "Daily reminder", subtitle: "One gentle nudge with everything due",
                    isOn: $app.reminders.dailyEnabled
                )
                ProfileDivider()
                HStack(spacing: 14) {
                    ProfileIcon(symbol: "clock")
                    Text("Reminder time")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(GardenPalette.ink)
                    Spacer(minLength: 8)
                    timePicker
                }
                .padding(14)
                .opacity(app.reminders.dailyEnabled ? 1 : 0.4)
                .disabled(!app.reminders.dailyEnabled)
            }
            Text("Remind me about")
                .gardenEyebrow()
                .padding(.top, 8)
            topicsCard
            SetupNotice(
                symbol: "drop",
                text: Text("Watering is daily. The morning reminder nudges you when a plant still needs a drink.")
            )
        }
        .onChange(of: app.reminders) { _, _ in
            app.save()
            app.rescheduleReminders()
        }
    }

    private var reminderTime: Binding<Date> {
        Binding(
            get: {
                Calendar.current.date(
                    bySettingHour: app.reminders.hour,
                    minute: app.reminders.minute ?? 0,
                    second: 0,
                    of: .now
                ) ?? .now
            },
            set: { date in
                let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
                app.reminders.hour = parts.hour ?? app.reminders.hour
                app.reminders.minute = parts.minute ?? 0
            }
        )
    }

    private var timePicker: some View {
        DatePicker(
            "Reminder time",
            selection: reminderTime,
            displayedComponents: .hourAndMinute
        )
        .labelsHidden()
        .datePickerStyle(.compact)
        .tint(GardenPalette.forest)
    }

    @ViewBuilder
    private var topicsCard: some View {
        @Bindable var app = app
        ProfileCard {
            Group {
                ProfileToggleRow(
                    symbol: "drop", title: "Watering", subtitle: "Based on soil, spot and weather",
                    isOn: $app.reminders.watering
                )
                ProfileDivider()
                ProfileToggleRow(
                    symbol: "leaf.arrow.triangle.circlepath", title: "Feeding",
                    subtitle: "When your plant food is ready", isOn: $app.reminders.feeding
                )
                ProfileDivider()
                ProfileToggleRow(
                    symbol: "leaf", title: "General care", subtitle: "Pruning, misting and turning",
                    isOn: $app.reminders.generalCare
                )
            }
            Group {
                ProfileDivider()
                ProfileToggleRow(
                    symbol: "heart.text.square", title: "Recovery check-ins", subtitle: "For plants in the clinic",
                    isOn: $app.reminders.recovery
                )
                ProfileDivider()
                ProfileToggleRow(
                    symbol: "exclamationmark.triangle", title: "Weather alerts",
                    subtitle: "Storms, heatwaves and cold nights", isOn: $app.reminders.weatherAlerts
                )
            }
        }
    }
}

// MARK: - Settings

/// Display name, experience switches and units. Saved with one button.
struct SettingsView: View {
    let app: AppModel
    @Binding var path: [ProfileRoute]

    @State private var name = ""
    @State private var preferences = CarePreferences()
    @State private var didSave = false

    var body: some View {
        ProfilePage(title: "Settings & preferences", path: $path) {
            Text("Profile")
                .gardenEyebrow()
            nameCard
            Text("Experience")
                .gardenEyebrow()
                .padding(.top, 6)
            ProfileCard {
                ProfileToggleRow(
                    symbol: "sparkle", title: "Haptic feedback", subtitle: "Gentle taps when you complete care",
                    isOn: $preferences.haptics
                )
                ProfileDivider()
                ProfileToggleRow(
                    symbol: "wind", title: "Garden animations", subtitle: "Turn off for calmer, still scenes",
                    isOn: $preferences.gardenAnimations
                )
                ProfileDivider()
                ProfileToggleRow(
                    symbol: "calendar", title: "Weekly garden digest",
                    subtitle: "A Sunday summary of how everyone’s doing", isOn: $preferences.weeklyDigest
                )
            }
            Text("Units")
                .gardenEyebrow()
                .padding(.top, 6)
            Picker("Temperature", selection: $preferences.usesCelsius) {
                Text("°C").tag(true)
                Text("°F").tag(false)
            }
            .pickerStyle(.segmented)
            .frame(width: 120)
            Button(didSave ? "Saved" : "Save preferences", action: save)
                .buttonStyle(SetupButtonStyle())
                .padding(.top, 20)
                .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .onAppear {
            name = app.profile.name
            preferences = app.preferences
        }
    }

    private func save() {
        app.preferences = preferences
        app.updateName(name)
        withAnimation {
            didSave = true
        }
    }

    @ViewBuilder
    private var nameCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Display name")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(GardenPalette.ink)
            TextField("Your name", text: $name)
                .textContentType(.givenName)
                .padding(.horizontal, 14)
                .frame(height: 50)
                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(GardenPalette.sunken))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(GardenPalette.borderStrong, lineWidth: 1)
                )
            Text("Shown on Home, your garden gate and Profile.")
                .font(.system(size: 12))
                .foregroundStyle(GardenPalette.inkSecondary)
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(GardenPalette.surface))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(GardenPalette.border, lineWidth: 1)
        )
    }
}

// MARK: - Previews
#Preview("Wishlist") {
    struct Host: View {
        @State private var path: [ProfileRoute] = []
        var body: some View {
            WishlistView(app: .previewWithPlants(), path: $path, onAddPlant: { _ in })
        }
    }
    return Host()
}

#Preview("Reminders") {
    struct Host: View {
        @State private var path: [ProfileRoute] = []
        var body: some View {
            RemindersView(app: .previewWithPlants(), path: $path)
        }
    }
    return Host()
}

#Preview("Settings") {
    struct Host: View {
        @State private var path: [ProfileRoute] = []
        var body: some View {
            SettingsView(app: .previewWithPlants(), path: $path)
        }
    }
    return Host()
}
