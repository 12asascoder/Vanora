import SwiftUI

struct GrowLocationView: View {
    @Bindable var store: AppStore
    @Bindable var model: OnboardingViewModel

    private let columns = [
        GridItem(.flexible(), spacing: SproutTheme.Space.compact),
        GridItem(.flexible(), spacing: SproutTheme.Space.compact)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: SproutTheme.Space.medium) {
            OnboardingHeader(title: "Where will you grow plants?") {
                model.step = .proceed
            }
            LazyVGrid(columns: columns, spacing: SproutTheme.Space.compact) {
                ForEach(GrowSpace.allCases) { space in
                    spaceCard(space)
                }
            }
            .padding(.horizontal, SproutTheme.Space.screen)
            weatherCard
            tipCard
            Spacer()
            GardenTerracottaButton(
                title: "Continue",
                enabled: model.canContinueSpaces
            ) {
                store.selectedSpaces = model.spaces
                store.persistAll()
                model.step = .purpose
            }
            .padding(.horizontal, SproutTheme.Space.screen)
            .padding(.bottom, 28)
        }
        .task {
            if let place = store.locationService.place, store.locationService.weather == nil {
                await store.locationService.apply(place)
            }
        }
    }

    private func spaceCard(_ space: GrowSpace) -> some View {
        let selected = model.spaces.contains(space)
        return Button(action: {
            Haptics.selection()
            model.toggleSpace(space)
        }, label: {
            GardenPanel(cornerRadius: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .top) {
                        Text(space.title)
                            .font(GardenType.serifHeading(15))
                            .foregroundColor(Palette.ink)
                            .multilineTextAlignment(.leading)
                        Spacer(minLength: 8)
                        addMark(selected: selected)
                    }
                    Text(space.subtitle)
                        .font(GardenType.roundedCaption(12))
                        .foregroundColor(Palette.ink.opacity(0.65))
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                }
                .padding(16)
                .frame(maxWidth: .infinity, minHeight: 132, alignment: .topLeading)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(selected ? Palette.terracotta : Color.clear, lineWidth: 2)
            }
        })
        .buttonStyle(.plain)
        .accessibilityLabel(space.title)
        .accessibilityHint(space.subtitle)
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
    }

    private func addMark(selected: Bool) -> some View {
        ZStack {
            Circle()
                .fill(Palette.terracotta)
                .frame(width: 26, height: 26)
            if selected {
                CheckMarkShape()
                    .stroke(Color.white, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                    .frame(width: 11, height: 8)
            } else {
                PlusMarkShape()
                    .stroke(Color.white, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                    .frame(width: 10, height: 10)
            }
        }
        .accessibilityHidden(true)
    }

    private var tipCard: some View {
        GardenPanel(cornerRadius: 16) {
            HStack(alignment: .top, spacing: SproutTheme.Space.compact) {
                ZStack {
                    Circle()
                        .fill(Palette.peach.opacity(0.45))
                        .frame(width: 36, height: 36)
                    SunMarkShape()
                        .fill(Palette.terracotta)
                        .frame(width: 16, height: 16)
                }
                .accessibilityHidden(true)
                Text(tipCopy)
                    .font(GardenType.roundedCaption(12))
                    .foregroundColor(Palette.ink.opacity(0.8))
            }
            .padding(14)
        }
        .padding(.horizontal, SproutTheme.Space.screen)
    }

    private var weatherCard: some View {
        GardenPanel(cornerRadius: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Local conditions now")
                    .font(GardenType.roundedCaption(12))
                    .foregroundColor(Palette.terracotta)
                Text(
                    PlaceInsights.growDetail(
                        place: store.locationService.place,
                        weather: store.locationService.weather
                    )
                )
                .font(GardenType.roundedCaption(12))
                .foregroundColor(Palette.ink.opacity(0.65))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
        }
        .padding(.horizontal, SproutTheme.Space.screen)
    }

    private var tipCopy: AttributedString {
        PlaceInsights.growTip(
            place: store.locationService.place,
            weather: store.locationService.weather,
            spaces: model.spaces
        )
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

private struct CheckMarkShape: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.midX - rect.width * 0.05, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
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

#Preview {
    GrowLocationView(store: .preview, model: OnboardingViewModel())
}
