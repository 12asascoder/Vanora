import SwiftUI

struct PlantKeepLocationView: View {
    @Bindable var store: AppStore
    @Bindable var model: OnboardingViewModel
    var onFinished: (() -> Void)?

    private let indoor = ["Living Room", "Bedroom", "Office", "Kitchen"]
    private let outdoor = ["Balcony", "Terrace", "Backyard", "Garden"]

    var body: some View {
        VStack(alignment: .leading, spacing: SproutTheme.Space.medium) {
            OnboardingHeader(title: "Where is your plant kept?") {
                model.step = model.keepReturnStep
            }
            section(title: "INDOOR", rooms: indoor) {
                HouseMarkShape()
                    .stroke(
                        Palette.ink.opacity(0.45),
                        style: StrokeStyle(lineWidth: 1.6, lineCap: .round, lineJoin: .round)
                    )
                    .frame(width: 14, height: 13)
            }
            customRow
            section(title: "OUTDOOR", rooms: outdoor) {
                SunMarkShape()
                    .stroke(
                        Palette.ink.opacity(0.45),
                        style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round)
                    )
                    .frame(width: 14, height: 14)
            }
            customRow
            if model.isCustomRoom {
                GardenPanel(cornerRadius: 16) {
                    TextField("Choose My Own Location", text: $model.customRoom)
                        .font(GardenType.roundedBody(15))
                        .foregroundColor(Palette.ink)
                        .padding()
                }
                .padding(.horizontal, SproutTheme.Space.screen)
            }
            Spacer()
            GardenTerracottaButton(
                title: "Continue",
                enabled: model.canContinueKeep,
                action: finish
            )
            .padding(.horizontal, SproutTheme.Space.screen)
            .padding(.bottom, 28)
        }
    }

    private func section<Icon: View>(title: String, rooms: [String], @ViewBuilder icon: () -> Icon) -> some View {
        VStack(alignment: .leading, spacing: SproutTheme.Space.compact) {
            HStack(spacing: 6) {
                icon()
                Text(title)
                    .font(GardenType.roundedCaption(11))
                    .foregroundColor(Palette.ink.opacity(0.45))
            }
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
            GardenPanel(cornerRadius: 18) {
                Text(room)
                    .font(GardenType.roundedBold(15))
                    .foregroundColor(Palette.ink)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(selected ? Palette.terracotta : Color.clear, lineWidth: 2)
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
            GardenPanel(cornerRadius: 16) {
                HStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .stroke(Palette.terracotta, lineWidth: 1.6)
                            .frame(width: 18, height: 18)
                        PlusMarkShape()
                            .stroke(Palette.terracotta, style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
                            .frame(width: 8, height: 8)
                    }
                    Text("Choose My Own Location")
                        .font(GardenType.roundedBold(15))
                        .foregroundColor(Palette.ink)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
            }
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

private struct HouseMarkShape: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.42))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.42))
        path.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.12, y: rect.minY + rect.height * 0.42))
        path.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.12, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.12, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.12, y: rect.minY + rect.height * 0.42))
        path.closeSubpath()
        return path
    }
}

private struct SunMarkShape: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        let inset = rect.insetBy(dx: rect.width * 0.22, dy: rect.height * 0.22)
        path.addEllipse(in: inset)
        for ray in 0..<8 {
            let angle = Double(ray) * .pi / 4
            let inner = CGPoint(
                x: rect.midX + cos(angle) * rect.width * 0.32,
                y: rect.midY + sin(angle) * rect.height * 0.32
            )
            let outer = CGPoint(
                x: rect.midX + cos(angle) * rect.width * 0.48,
                y: rect.midY + sin(angle) * rect.height * 0.48
            )
            path.move(to: inner)
            path.addLine(to: outer)
        }
        return path
    }
}

private struct PlusMarkShape: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}

#Preview {
    PlantKeepLocationView(store: .preview, model: OnboardingViewModel())
        .sproutScreen()
}
