import SwiftUI

struct LocationPermissionView: View {
    @Bindable var store: AppStore
    @Bindable var model: OnboardingViewModel
    @State private var showManual = false
    @State private var isWorking = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            pinBadge
                .padding(.bottom, SproutTheme.Space.wide)
            Text("Let’s grow where\nyou are")
                .font(GardenType.serifTitle(28))
                .foregroundColor(Palette.ink)
                .multilineTextAlignment(.center)
            Text(
                "Your location helps \(SproutConstants.appName) understand your local weather "
                    + "and growing conditions, so we can recommend plants that "
                    + "suit your environment."
            )
            .font(GardenType.roundedBody(15))
            .foregroundColor(Palette.ink.opacity(0.7))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 8)
            .padding(.top, 10)
            GardenPanel(cornerRadius: 16) {
                VStack(alignment: .leading, spacing: SproutTheme.Space.large) {
                    benefitRow(.weather)
                    benefitRow(.matches)
                }
                .padding(16)
            }
            .padding(.top, SproutTheme.Space.huge)
            if let error = store.locationService.errorMessage {
                Text(error)
                    .font(GardenType.roundedCaption(12))
                    .foregroundColor(Palette.terracotta)
                    .multilineTextAlignment(.center)
                    .padding(.top, SproutTheme.Space.medium)
            }
            Spacer()
            GardenTextLink(title: "Maybe later") {
                model.step = .proceed
            }
            .padding(.bottom, SproutTheme.Space.compact)
            GardenTextLink(title: "Enter location manually") {
                showManual = true
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .padding(.bottom, SproutTheme.Space.medium)
            GardenTerracottaButton(
                title: isWorking ? "Finding you…" : "Allow Location",
                enabled: isWorking == false,
                action: allowLocation
            )
            .padding(.bottom, 28)
        }
        .padding(.horizontal, SproutTheme.Space.screen)
        .sheet(isPresented: $showManual) {
            ManualLocationSheet(
                onPick: { place in
                    showManual = false
                    Task { await save(place) }
                },
                onClose: { showManual = false }
            )
        }
    }

    private var pinBadge: some View {
        ZStack {
            Circle()
                .fill(Palette.cream.opacity(0.85))
                .frame(width: 168, height: 168)
            Circle()
                .fill(Palette.peach.opacity(0.55))
                .frame(width: 118, height: 118)
            Circle()
                .fill(Palette.cream)
                .overlay(Circle().stroke(Palette.woodLight.opacity(0.7), lineWidth: 0.8))
                .frame(width: 72, height: 72)
            LocationPinShape()
                .fill(Palette.terracotta)
                .frame(width: 22, height: 30)
        }
        .accessibilityHidden(true)
    }

    private func benefitRow(_ item: LocationBenefit) -> some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                Circle()
                    .fill(Palette.cream.darker(0.03))
                    .overlay(Circle().stroke(Palette.woodLight.opacity(0.7), lineWidth: 0.8))
                Group {
                    switch item {
                    case .weather:
                        CloudMarkShape().fill(Palette.terracotta)
                    case .matches:
                        MiniLeafMark().fill(Palette.terracotta)
                    }
                }
                .frame(width: 16, height: 16)
            }
            .frame(width: 44, height: 44)
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(GardenType.serifHeading(16))
                    .foregroundColor(Palette.ink)
                Text(item.subtitle)
                    .font(GardenType.roundedCaption(12))
                    .foregroundColor(Palette.ink.opacity(0.65))
            }
            Spacer(minLength: 0)
        }
    }

    private func allowLocation() {
        isWorking = true
        Task {
            await store.locationService.requestAndResolve()
            store.syncPlaceFromLocation()
            isWorking = false
            if store.locationService.place?.hasCoordinates == true {
                model.step = .proceed
            }
        }
    }

    private func save(_ place: PlaceSnapshot) async {
        isWorking = true
        await store.locationService.apply(place)
        store.syncPlaceFromLocation()
        isWorking = false
        model.step = .proceed
    }
}

private enum LocationBenefit {
    case weather
    case matches

    var title: String {
        switch self {
        case .weather: "Local weather"
        case .matches: "Better plant matches"
        }
    }

    var subtitle: String {
        switch self {
        case .weather: "Get care guidance based on your local conditions."
        case .matches: "Discover plants suited to your environment."
        }
    }
}

private struct LocationPinShape: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        let radius = min(rect.width, rect.height * 0.55) / 2
        let center = CGPoint(x: rect.midX, y: rect.minY + radius)
        path.addEllipse(
            in: CGRect(
                x: center.x - radius,
                y: center.y - radius,
                width: radius * 2,
                height: radius * 2
            )
        )
        path.move(to: CGPoint(x: center.x - radius * 0.85, y: center.y + radius * 0.35))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: center.x + radius * 0.85, y: center.y + radius * 0.35))
        path.closeSubpath()
        return path
    }
}

private struct CloudMarkShape: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addEllipse(
            in: CGRect(
                x: rect.minX,
                y: rect.midY - rect.height * 0.15,
                width: rect.width * 0.55,
                height: rect.height * 0.55
            )
        )
        path.addEllipse(
            in: CGRect(
                x: rect.midX - rect.width * 0.25,
                y: rect.minY,
                width: rect.width * 0.55,
                height: rect.height * 0.55
            )
        )
        path.addEllipse(
            in: CGRect(
                x: rect.maxX - rect.width * 0.5,
                y: rect.midY - rect.height * 0.1,
                width: rect.width * 0.5,
                height: rect.height * 0.5
            )
        )
        return path
    }
}

private struct MiniLeafMark: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.minY), control: CGPoint(x: rect.minX, y: rect.midY))
        path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.maxY), control: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}

#Preview {
    LocationPermissionView(store: .preview, model: OnboardingViewModel())
}
