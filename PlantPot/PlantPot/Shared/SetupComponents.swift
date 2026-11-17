import SwiftUI

// MARK: - Buttons

/// Kinds of full-width button used through setup and profile.
enum SetupButtonKind {
    case primary
    case secondary
    case tertiary
    case destructive
}

/// Full-width button that greys out when disabled.
struct SetupButtonStyle: ButtonStyle {
    var kind: SetupButtonKind = .primary
    var height: CGFloat = 56

    func makeBody(configuration: Configuration) -> some View {
        SetupButtonBody(configuration: configuration, kind: kind, height: height)
    }
}

private struct SetupButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let kind: SetupButtonKind
    let height: CGFloat

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        configuration.label
            .font(.system(size: kind == .tertiary ? 16 : 17, weight: .semibold))
            .foregroundStyle(foreground)
            .frame(maxWidth: kind == .tertiary ? nil : .infinity)
            .frame(height: kind == .tertiary ? 44 : height)
            .padding(.horizontal, kind == .tertiary ? 12 : 0)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(background)
            )
            .overlay {
                if kind == .destructive {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(GardenPalette.border, lineWidth: 1)
                }
            }
            .contentShape(Rectangle())
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }

    private var foreground: Color {
        guard isEnabled else {
            return GardenPalette.inkTertiary
        }
        switch kind {
        case .primary:
            return GardenPalette.surface
        case .secondary, .tertiary:
            return GardenPalette.forest
        case .destructive:
            return GardenPalette.crit
        }
    }

    private var background: Color {
        guard isEnabled else {
            return kind == .tertiary ? .clear : GardenPalette.sunken
        }
        switch kind {
        case .primary:
            return GardenPalette.forest
        case .secondary:
            return GardenPalette.sageSoft
        case .tertiary:
            return .clear
        case .destructive:
            return GardenPalette.surface
        }
    }
}

// MARK: - Progress and ticks

/// Three short bars showing progress through a part of setup.
struct SetupStepDots: View {
    let current: Int
    var total = 3

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<total, id: \.self) { index in
                Capsule()
                    .fill(index < current ? GardenPalette.forest : GardenPalette.wood.opacity(0.22))
                    .frame(height: 4)
            }
        }
        .frame(width: 120)
        .animation(.easeInOut(duration: 0.3), value: current)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Step \(current) of \(total)")
    }
}

/// Round tick that fills green when selected.
struct OptionTick: View {
    let isOn: Bool
    var diameter: CGFloat = 26

    var body: some View {
        ZStack {
            Circle()
                .fill(isOn ? GardenPalette.forest : Color.clear)
            Circle()
                .strokeBorder(isOn ? GardenPalette.forest : GardenPalette.borderStrong, lineWidth: 2)
            Image(systemName: "checkmark")
                .font(.system(size: diameter * 0.5, weight: .heavy))
                .foregroundStyle(GardenPalette.surface)
                .opacity(isOn ? 1 : 0)
                .scaleEffect(isOn ? 1 : 0.4)
        }
        .frame(width: diameter, height: diameter)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isOn)
        .accessibilityHidden(true)
    }
}

// MARK: - Rows and tiles

/// A selectable row: plant thumbnail, title, subtitle and a tick, optionally with extra trailing content.
struct ChoiceRow<Trailing: View>: View {
    let artName: String
    let title: String
    let subtitle: String
    let isOn: Bool
    var tint: UInt32?
    var italicSubtitle = false
    /// Plant name for a bundled real photo; nil keeps the illustration.
    var photoName: String?
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(spacing: 12) {
            GardenPlantThumbnail(artName: artName, side: 58, tint: tint, photoName: photoName)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(GardenPalette.ink)
                if !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.system(size: 13))
                        .italic(italicSubtitle)
                        .foregroundStyle(GardenPalette.inkSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 8)
            trailing()
            OptionTick(isOn: isOn)
        }
        .padding(.vertical, 8)
        .padding(.leading, 8)
        .padding(.trailing, 14)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(isOn ? GardenPalette.sageSoft.opacity(0.6) : GardenPalette.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(isOn ? GardenPalette.forest : GardenPalette.border, lineWidth: isOn ? 2 : 1)
        )
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

extension ChoiceRow where Trailing == EmptyView {
    init(
        artName: String, title: String, subtitle: String, isOn: Bool, tint: UInt32? = nil, photoName: String? = nil
    ) {
        self.init(artName: artName, title: title, subtitle: subtitle, isOn: isOn, tint: tint, photoName: photoName) {
            EmptyView()
        }
    }
}

/// Square-ish tile with a coloured icon, used for spaces and spots.
struct PlaceTile: View {
    let symbol: String
    let colors: (fill: UInt32, ink: UInt32)
    let title: String
    let subtitle: String
    let isOn: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(Color(gardenHex: colors.ink))
                .frame(width: 40, height: 40)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color(gardenHex: colors.fill)))
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(GardenPalette.ink)
            Text(subtitle)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(GardenPalette.inkSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .overlay(alignment: .topTrailing) {
            OptionTick(isOn: isOn, diameter: 22)
                .padding(10)
        }
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(isOn ? GardenPalette.sageSoft.opacity(0.6) : GardenPalette.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(isOn ? GardenPalette.forest : GardenPalette.border, lineWidth: isOn ? 2 : 1)
        )
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

// MARK: - Notices

enum NoticeTone {
    case tip
    case success
    case warning

    var fill: Color {
        switch self {
        case .tip:
            return GardenPalette.sunSoft
        case .success:
            return GardenPalette.okSoft
        case .warning:
            return Color(gardenHex: 0xF7E7BF)
        }
    }

    var ink: Color {
        switch self {
        case .tip:
            return GardenPalette.woodInk
        case .success:
            return GardenPalette.okInk
        case .warning:
            return GardenPalette.careInk
        }
    }
}

/// Soft coloured message with an icon.
struct SetupNotice: View {
    let symbol: String
    let text: Text
    var tone: NoticeTone = .tip

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(tone.ink)
                .padding(.top, 2)
            text
                .font(.system(size: 15))
                .foregroundStyle(GardenPalette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(tone.fill))
    }
}

// MARK: - Viewfinder brackets

/// Four rounded corner brackets, like a camera viewfinder.
struct CornerBrackets: Shape {
    var length: CGFloat = 40
    var radius: CGFloat = 18

    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        let corners: [(CGPoint, CGVector)] = [
            (CGPoint(x: rect.minX, y: rect.minY), CGVector(dx: 1, dy: 1)),
            (CGPoint(x: rect.maxX, y: rect.minY), CGVector(dx: -1, dy: 1)),
            (CGPoint(x: rect.minX, y: rect.maxY), CGVector(dx: 1, dy: -1)),
            (CGPoint(x: rect.maxX, y: rect.maxY), CGVector(dx: -1, dy: -1))
        ]
        for (corner, sign) in corners {
            path.move(to: CGPoint(x: corner.x, y: corner.y + sign.dy * length))
            path.addLine(to: CGPoint(x: corner.x, y: corner.y + sign.dy * radius))
            path.addQuadCurve(
                to: CGPoint(x: corner.x + sign.dx * radius, y: corner.y),
                control: corner
            )
            path.addLine(to: CGPoint(x: corner.x + sign.dx * length, y: corner.y))
        }
        return path
    }
}

// MARK: - Previews

#Preview("Setup components") {
    ScrollView {
        VStack(alignment: .leading, spacing: 14) {
            SetupStepDots(current: 3)
            OptionTick(isOn: true)
            ChoiceRow(artName: "plant-tomato-healthy", title: "Tomato", subtitle: "Balcony", isOn: true)
            PlaceTile(
                symbol: "door.left.hand.open",
                colors: (fill: 0xE8F2DF, ink: 0x3E6B45),
                title: "Balcony",
                subtitle: "Bright and breezy",
                isOn: true
            )
            SetupNotice(symbol: "leaf.fill", text: Text("Water when the top soil feels dry."))
        }
        .padding()
    }
    .background(GardenPalette.canvas)
}
