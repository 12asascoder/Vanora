import SwiftUI

struct SettingsView: View {
    @Bindable var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var hapticsOn = true
    @State private var weeklyDigest = true

    var body: some View {
        VStack(alignment: .leading, spacing: SproutTheme.Space.medium) {
            SproutScreenHeader(title: "Settings & Preferences") { dismiss() }
            group(title: "CARE") {
                toggle("Haptic feedback on actions", isOn: $hapticsOn)
                toggle("Weekly garden digest", isOn: $weeklyDigest)
            }
            group(title: "TEXT SIZE") {
                fontSizeRow
            }
            group(title: "PROFILE") {
                LabeledContent("Display name") {
                    TextField("Name", text: $store.session.userName)
                        .multilineTextAlignment(.trailing)
                        .foregroundStyle(SproutTheme.textSecondary)
                }
                .padding()
            }
            .background(SproutTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: SproutTheme.Radius.card, style: .continuous))
            .padding(.horizontal, SproutTheme.Space.screen)
            Text("Name changes show up on Home and Profile immediately.")
                .font(SproutTheme.Typeface.caption())
                .foregroundStyle(SproutTheme.textSecondary)
                .padding(.horizontal, SproutTheme.Space.screen)
            Spacer()
            SproutPrimaryButton(title: "Save preferences") {
                store.profile.name = store.session.userName
                SproutTheme.fontScale = CGFloat(store.fontScale)
                store.persistAll()
                Haptics.success()
                dismiss()
            }
            .padding(.horizontal, SproutTheme.Space.screen)
            .padding(.bottom, 28)
        }
        .sproutScreen()
        .sproutHideNavBar()
        .sproutInteractivePop()
    }

    private func group(title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: SproutTheme.Space.compact) {
            Text(title)
                .font(SproutTheme.Typeface.chip())
                .foregroundStyle(SproutTheme.textTertiary)
                .padding(.horizontal, SproutTheme.Space.screen)
            content()
        }
    }

    private var fontSizeRow: some View {
        HStack {
            Text("App text")
                .font(SproutTheme.Typeface.heading())
                .foregroundStyle(SproutTheme.textPrimary)
            Spacer()
            Button {
                store.bumpFontScale(-1)
            } label: {
                Image(systemName: "textformat.size.smaller")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(SproutTheme.primary)
                    .frame(width: 36, height: 36)
                    .background(SproutTheme.healthySoft)
                    .clipShape(Circle())
            }
            .disabled(store.fontScale <= Double(SproutTheme.fontScaleMin) + 0.01)
            .accessibilityLabel("Decrease text size")
            Text(store.fontScaleLabel)
                .font(SproutTheme.Typeface.captionBold())
                .foregroundStyle(SproutTheme.textSecondary)
                .frame(minWidth: 72)
            Button {
                store.bumpFontScale(1)
            } label: {
                Image(systemName: "textformat.size.larger")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(SproutTheme.primary)
                    .frame(width: 36, height: 36)
                    .background(SproutTheme.healthySoft)
                    .clipShape(Circle())
            }
            .disabled(store.fontScale >= Double(SproutTheme.fontScaleMax) - 0.01)
            .accessibilityLabel("Increase text size")
        }
        .padding()
        .background(SproutTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: SproutTheme.Radius.card, style: .continuous))
        .padding(.horizontal, SproutTheme.Space.screen)
    }

    private func toggle(_ title: String, isOn: Binding<Bool>) -> some View {
        Toggle(title, isOn: isOn)
            .font(SproutTheme.Typeface.heading())
            .foregroundStyle(SproutTheme.textPrimary)
            .tint(SproutTheme.primary)
            .padding()
            .background(SproutTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: SproutTheme.Radius.card, style: .continuous))
            .padding(.horizontal, SproutTheme.Space.screen)
    }
}

struct LocationSpacesView: View {
    @Bindable var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var rooms = ["Living room", "Bedroom", "Balcony", "Window"]
    @State private var showManual = false

    var body: some View {
        VStack(alignment: .leading, spacing: SproutTheme.Space.medium) {
            SproutScreenHeader(title: "Location & spaces") { dismiss() }
            HStack {
                Image(systemName: "mappin.and.ellipse")
                    .foregroundStyle(SproutTheme.primary)
                Text(store.locationService.weatherLine)
                    .font(SproutTheme.Typeface.caption())
                    .foregroundStyle(SproutTheme.textSecondary)
            }
            .padding()
            .background(SproutTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: SproutTheme.Radius.card, style: .continuous))
            .padding(.horizontal, SproutTheme.Space.screen)
            Button("Enter location manually") {
                showManual = true
            }
            .font(SproutTheme.Typeface.bodyBold())
            .foregroundStyle(SproutTheme.primary)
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
                .font(SproutTheme.Typeface.chip())
                .foregroundStyle(SproutTheme.textTertiary)
                .padding(.horizontal, SproutTheme.Space.screen)
            ForEach(rooms, id: \.self) { room in
                HStack {
                    Text(room)
                        .font(SproutTheme.Typeface.heading())
                    Spacer()
                    Text("\(store.plants.filter { $0.room.lowercased() == room.lowercased() }.count) plants")
                        .font(SproutTheme.Typeface.caption())
                        .foregroundStyle(SproutTheme.textSecondary)
                }
                .padding()
                .background(SproutTheme.card)
                .clipShape(RoundedRectangle(cornerRadius: SproutTheme.Radius.card, style: .continuous))
                .padding(.horizontal, SproutTheme.Space.screen)
            }
            Button("Request location again") {
                store.locationService.requestWhenInUse()
            }
            .font(SproutTheme.Typeface.bodyBold())
            .foregroundStyle(SproutTheme.primary)
            .padding(.horizontal, SproutTheme.Space.screen)
            Spacer()
            SproutPrimaryButton(title: "Save location") {
                store.persistAll()
                dismiss()
            }
            .padding(.horizontal, SproutTheme.Space.screen)
            .padding(.bottom, 28)
        }
        .sproutScreen()
        .sproutHideNavBar()
        .sproutInteractivePop()
    }
}

#Preview {
    SettingsView(store: .preview)
}
