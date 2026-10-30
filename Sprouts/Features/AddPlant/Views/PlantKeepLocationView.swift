import SwiftUI

struct PlantKeepLocationView: View {
    @Bindable var store: AppStore
    @Bindable var model: OnboardingViewModel
    var onFinished: (() -> Void)?

    private let indoor = ["Living Room", "Bedroom", "Office", "Kitchen"]
    private let outdoor = ["Balcony", "Terrace", "Backyard", "Garden"]

    var body: some View {
        VStack(alignment: .leading, spacing: SproutTheme.Space.medium) {
            SproutScreenHeader(title: "Where is your plant kept?") {
                model.step = model.keepReturnStep
            }
            section(title: "INDOOR", symbol: "house.fill", rooms: indoor)
            customRow
            section(title: "OUTDOOR", symbol: "sun.max.fill", rooms: outdoor)
            customRow
            if model.isCustomRoom {
                TextField("Choose My Own Location", text: $model.customRoom)
                    .font(SproutTheme.Typeface.body())
                    .padding()
                    .background(SproutTheme.card)
                    .clipShape(
                        RoundedRectangle(cornerRadius: SproutTheme.Radius.search, style: .continuous)
                    )
                    .padding(.horizontal, SproutTheme.Space.screen)
            }
            Spacer()
            SproutPrimaryButton(
                title: "Continue",
                enabled: model.canContinueKeep,
                action: finish
            )
            .padding(.horizontal, SproutTheme.Space.screen)
            .padding(.bottom, 28)
        }
    }

    private func section(title: String, symbol: String, rooms: [String]) -> some View {
        VStack(alignment: .leading, spacing: SproutTheme.Space.compact) {
            Label(title, systemImage: symbol)
                .font(SproutTheme.Typeface.chip())
                .foregroundStyle(SproutTheme.textTertiary)
                .padding(.horizontal, SproutTheme.Space.screen)
            LazyVGrid(
                columns: [GridItem(.flexible()), GridItem(.flexible())],
                spacing: SproutTheme.Space.compact
            ) {
                ForEach(rooms, id: \.self) { room in
                    roomChip(room)
                }
            }
            .padding(.horizontal, SproutTheme.Space.screen)
        }
    }

    private func roomChip(_ room: String) -> some View {
        let selected = model.keepRoom == room && model.isCustomRoom == false
        return Button {
            Haptics.selection()
            model.keepRoom = room
            model.isCustomRoom = false
        } label: {
            Text(room)
                .font(SproutTheme.Typeface.bodyBold())
                .foregroundStyle(SproutTheme.textPrimary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(SproutTheme.card)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(selected ? SproutTheme.stroke : Color.clear, lineWidth: 2)
                }
        }
        .buttonStyle(.plain)
    }

    private var customRow: some View {
        Button {
            Haptics.selection()
            model.isCustomRoom = true
            model.keepRoom = ""
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "plus.circle")
                    .foregroundStyle(SproutTheme.primary)
                Text("Choose My Own Location")
                    .font(SproutTheme.Typeface.bodyBold())
                    .foregroundStyle(SproutTheme.textPrimary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(SproutTheme.spaceCard)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
        .padding(.horizontal, SproutTheme.Space.screen)
    }

    private func finish() {
        guard let plant = model.identifiedPlant else { return }
        store.addPlant(plant, room: model.keepRoomValue, photo: model.identifiedPhoto)
        if model.advancePending() {
            model.keepRoom = ""
            model.customRoom = ""
            model.isCustomRoom = false
            return
        }
        if store.session.hasCompletedOnboarding == false {
            store.session.hasCompletedOnboarding = true
            store.profile.name = store.session.userName
            store.persistAll()
        }
        onFinished?()
    }
}

#Preview {
    PlantKeepLocationView(store: .preview, model: OnboardingViewModel())
        .sproutScreen()
}
