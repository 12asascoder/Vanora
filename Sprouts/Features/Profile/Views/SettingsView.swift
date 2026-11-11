import SwiftUI

struct SettingsView: View {
    @Bindable var store: AppStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SproutScreenHeader(title: "Settings & preferences") { dismiss() }

            sectionLabel("PROFILE")
            nameField

            sectionLabel("EXPERIENCE")
            toggleRow("Haptic feedback", $store.hapticsEnabled)
            toggleRow("Garden animations", $store.gardenAnimationsEnabled)
            toggleRow("Weekly garden digest", Binding(
                get: { store.reminders.generalCareOn },
                set: { store.reminders.generalCareOn = $0 }
            ))

            Spacer()
            SproutPrimaryButton(title: "Save preferences") {
                store.profile.name = store.session.userName
                SproutTheme.fontScale = CGFloat(store.fontScale)
                store.persistAll()
                Haptics.success()
                withAnimation(.easeInOut(duration: 0.25)) {
                    dismiss()
                }
            }
            .padding(.horizontal, SproutTheme.Space.screen)
            .padding(.bottom, 28)
        }
        .plantPotStageScreen()
        .sproutHideNavBar()
        .sproutInteractivePop()
    }

    private func sectionLabel(_ title: String) -> some View {
        Text(title)
            .font(PlantPotChrome.caption(11))
            .foregroundColor(PlantPotChrome.muted)
            .tracking(0.6)
            .padding(.horizontal, SproutTheme.Space.screen)
    }

    private var nameField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Display name")
                .font(PlantPotChrome.caption(12))
                .foregroundColor(PlantPotChrome.muted)
            TextField("Name", text: $store.session.userName)
                .font(PlantPotChrome.heading(16))
                .foregroundColor(PlantPotChrome.ink)
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(PlantPotChrome.cream.opacity(0.8))
                )
        }
        .padding(14)
        .background(cardFill)
        .overlay(cardStroke)
        .padding(.horizontal, SproutTheme.Space.screen)
    }

    private func toggleRow(_ title: String, _ isOn: Binding<Bool>) -> some View {
        Toggle(title, isOn: Binding(
            get: { isOn.wrappedValue },
            set: { value in
                withAnimation(.easeInOut(duration: 0.25)) {
                    isOn.wrappedValue = value
                }
            }
        ))
        .font(PlantPotChrome.heading(16))
        .foregroundColor(PlantPotChrome.ink)
        .tint(PlantPotChrome.forest)
        .padding(14)
        .background(cardFill)
        .overlay(cardStroke)
        .padding(.horizontal, SproutTheme.Space.screen)
    }

    private var cardFill: some View {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
            .fill(PlantPotChrome.card.opacity(0.96))
    }

    private var cardStroke: some View {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
            .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
    }
}

struct LocationSpacesView: View {
    @Bindable var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var rooms = ["Living room", "Bedroom", "Balcony", "Terrace", "Plant clinic"]
    @State private var showManual = false
    @State private var useCurrentLocation = true

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SproutScreenHeader(title: "Location & spaces") { dismiss() }

                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(store.profile.locationName)
                            .font(PlantPotChrome.heading(16))
                            .foregroundColor(PlantPotChrome.ink)
                        Text(store.locationService.weatherLine)
                            .font(PlantPotChrome.caption(12))
                            .foregroundColor(PlantPotChrome.muted)
                    }
                    Spacer()
                    Button("Change") { showManual = true }
                        .font(PlantPotChrome.heading(14))
                        .foregroundColor(PlantPotChrome.forest)
                }
                .padding(14)
                .background(cardFill)
                .overlay(cardStroke)
                .padding(.horizontal, SproutTheme.Space.screen)
                .sheet(isPresented: $showManual) {
                    ManualLocationSheet(
                        onPick: { place in
                            showManual = false
                            Task {
                                await store.locationService.apply(place)
                                store.syncPlaceFromLocation()
                            }
                        },
                        onClose: { showManual = false }
                    )
                }

                Text("YOUR SPACES")
                    .font(PlantPotChrome.caption(11))
                    .foregroundColor(PlantPotChrome.muted)
                    .tracking(0.6)
                    .padding(.horizontal, SproutTheme.Space.screen)

                ForEach(rooms, id: \.self) { room in
                    HStack {
                        Text(room)
                            .font(PlantPotChrome.heading(16))
                            .foregroundColor(PlantPotChrome.ink)
                        Spacer()
                        Text("\(store.plants.filter { $0.room.lowercased() == room.lowercased() }.count) plants")
                            .font(PlantPotChrome.caption(12))
                            .foregroundColor(PlantPotChrome.muted)
                    }
                    .padding(14)
                    .background(cardFill)
                    .overlay(cardStroke)
                    .padding(.horizontal, SproutTheme.Space.screen)
                }

                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        rooms.append("New space \(rooms.count + 1)")
                    }
                } label: {
                    Text("+ Add a space")
                        .font(PlantPotChrome.heading(15))
                        .foregroundColor(PlantPotChrome.forest)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Capsule().fill(PlantPotChrome.card.opacity(0.96)))
                        .overlay(Capsule().stroke(PlantPotChrome.forest.opacity(0.25), lineWidth: 1))
                }
                .buttonStyle(.plain)
                .padding(.horizontal, SproutTheme.Space.screen)

                Toggle("Use my current location again", isOn: $useCurrentLocation)
                    .font(PlantPotChrome.body(15))
                    .tint(PlantPotChrome.forest)
                    .padding(.horizontal, SproutTheme.Space.screen)
                    .onChange(of: useCurrentLocation) { _, enabled in
                        if enabled {
                            store.locationService.requestWhenInUse()
                        }
                    }

                SproutPrimaryButton(title: "Save location") {
                    store.persistAll()
                    dismiss()
                }
                .padding(.horizontal, SproutTheme.Space.screen)
                .padding(.bottom, 28)
            }
        }
        .plantPotStageScreen()
        .sproutHideNavBar()
        .sproutInteractivePop()
    }

    private var cardFill: some View {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
            .fill(PlantPotChrome.card.opacity(0.96))
    }

    private var cardStroke: some View {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
            .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
    }
}

#Preview {
    SettingsView(store: .preview)
        .environmentObject(GardenStore())
}
