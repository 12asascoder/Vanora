import SwiftUI

// MARK: - Living room furniture

/// Flat pastel living-room set piece matching the indoor garden reference.
struct GardenLivingRoomArt: View {
    let size: CGSize
    let weather: GardenWeatherMood
    let time: Double

    var body: some View {
        ZStack(alignment: .topLeading) {
            staticRoom
            LivingRoomWindow(size: size, weather: weather, time: time)
        }
        .frame(width: size.width, height: size.height)
        .allowsHitTesting(false)
    }

    /// Furniture without the display clock — only the window sky animates.
    private var staticRoom: some View {
        ZStack(alignment: .topLeading) {
            LivingRoomShell(size: size)
            LivingRoomShelves(size: size)
            LivingRoomTelevision(size: size)
            LivingRoomSofa(size: size)
            LivingRoomRug(size: size)
            LivingRoomCat(size: size)
            LivingRoomGardener(size: size)
        }
    }
}

// MARK: - Shell

private struct LivingRoomShell: View {
    let size: CGSize

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color(gardenHex: 0xFBF6EC)
            LinearGradient(
                colors: [Color(gardenHex: 0xF7EFE0), Color(gardenHex: 0xFBF6EC).opacity(0)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: size.height * 0.55)
            Rectangle()
                .fill(Color(gardenHex: 0xE6D2A8))
                .frame(height: size.height * 0.48)
                .offset(y: size.height * 0.52)
            floorPlanks
            Rectangle()
                .fill(Color(gardenHex: 0xD7C093))
                .frame(height: 4)
                .offset(y: size.height * 0.52)
        }
    }

    private var floorPlanks: some View {
        Canvas { context, canvasSize in
            let top = canvasSize.height * 0.52
            let count = 10
            for index in 0..<count {
                let boardY = top + CGFloat(index) * (canvasSize.height * 0.48 / CGFloat(count))
                var line = Path()
                line.move(to: CGPoint(x: 0, y: boardY))
                line.addLine(to: CGPoint(x: canvasSize.width, y: boardY))
                context.stroke(line, with: .color(Color(gardenHex: 0xC9B07E).opacity(0.55)), lineWidth: 1)
            }
        }
    }
}

// MARK: - Window

private struct LivingRoomWindow: View {
    let size: CGSize
    let weather: GardenWeatherMood
    let time: Double

    var body: some View {
        let frame = CGRect(
            x: size.width * 0.40,
            y: size.height * 0.10,
            width: size.width * 0.38,
            height: size.height * 0.28
        )
        return ZStack {
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(Color(gardenHex: 0xC5D9B8))
                .frame(width: 18, height: frame.height + 20)
                .offset(x: -frame.width / 2 - 4)
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(Color(gardenHex: 0xC5D9B8))
                .frame(width: 18, height: frame.height + 20)
                .offset(x: frame.width / 2 + 4)

            ZStack {
                windowSky
                windowHills
                GardenWindowWeather(
                    size: CGSize(width: frame.width, height: frame.height),
                    weather: weather,
                    time: time
                )
                Path { path in
                    path.move(to: CGPoint(x: 0, y: frame.height / 2))
                    path.addLine(to: CGPoint(x: frame.width, y: frame.height / 2))
                    path.move(to: CGPoint(x: frame.width / 2, y: 0))
                    path.addLine(to: CGPoint(x: frame.width / 2, y: frame.height))
                }
                .stroke(Color.white.opacity(0.55), lineWidth: 2)
            }
            .frame(width: frame.width, height: frame.height)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(Color(gardenHex: 0xE8D9B4), lineWidth: 7)
            )

            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(Color(gardenHex: 0xF3E6C8))
                .frame(width: frame.width + 24, height: 12)
                .offset(y: frame.height / 2 + 10)
        }
        .position(x: frame.midX, y: frame.midY)
    }

    private var windowSky: some View {
        let colors = GardenSkyBackdrop.colors(for: weather)
        return LinearGradient(
            colors: [colors.top, colors.top.opacity(0.85), colors.bottom.opacity(0.55)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private var windowHills: some View {
        ZStack(alignment: .bottom) {
            Capsule()
                .fill(Color(gardenHex: 0x8FBA6A))
                .frame(width: size.width * 0.28, height: size.height * 0.06)
                .offset(x: -20, y: -4)
            Capsule()
                .fill(Color(gardenHex: 0x7AA85A))
                .frame(width: size.width * 0.22, height: size.height * 0.05)
                .offset(x: 28, y: 0)
            Capsule()
                .fill(Color(gardenHex: 0x5E8A45))
                .frame(width: 16, height: 28)
                .offset(x: 36, y: -14)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
    }

}

// MARK: - Pieces

private struct LivingRoomSofa: View {
    let size: CGSize

    var body: some View {
        let width = size.width * 0.40
        let height = size.height * 0.14
        return ZStack {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(gardenHex: 0xA9C9B4))
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(gardenHex: 0x9BBFA8))
                .frame(width: width * 0.92, height: height * 0.45)
                .offset(y: -height * 0.22)
            HStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color(gardenHex: 0xF0C3A0))
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color(gardenHex: 0xF7F2E8))
                    .overlay(
                        Image(systemName: "xmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(Color(gardenHex: 0xE5D9C4))
                    )
            }
            .frame(width: width * 0.78, height: height * 0.38)
            .offset(y: height * 0.12)
            HStack {
                Capsule().fill(Color(gardenHex: 0xC9A56E)).frame(width: 6, height: 10)
                Spacer()
                Capsule().fill(Color(gardenHex: 0xC9A56E)).frame(width: 6, height: 10)
            }
            .frame(width: width * 0.7)
            .offset(y: height * 0.52)
        }
        .frame(width: width, height: height)
        .position(x: size.width * 0.72, y: size.height * 0.52)
    }
}

private struct LivingRoomTelevision: View {
    let size: CGSize

    var body: some View {
        VStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(Color(gardenHex: 0x2C3340))
                .frame(width: size.width * 0.22, height: size.height * 0.11)
                .overlay(
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color(gardenHex: 0x1A2030), Color(gardenHex: 0x3A4560)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .padding(6)
                )
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(Color(gardenHex: 0xCFAE78))
                .frame(width: size.width * 0.26, height: 14)
        }
        .position(x: size.width * 0.20, y: size.height * 0.46)
    }
}

private struct LivingRoomShelves: View {
    let size: CGSize

    var body: some View {
        VStack(spacing: 18) {
            shelfRow(hasFrame: true)
            shelfRow(hasFrame: false)
        }
        .position(x: size.width * 0.18, y: size.height * 0.26)
    }

    private func shelfRow(hasFrame: Bool) -> some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(Color(gardenHex: 0xD4B483))
                .frame(width: size.width * 0.22, height: 8)
            HStack(alignment: .bottom, spacing: 6) {
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(Color(gardenHex: 0x7A9E6A))
                    .frame(width: 10, height: 22)
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(Color(gardenHex: 0xE08A6A))
                    .frame(width: 10, height: 18)
                if hasFrame {
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(Color(gardenHex: 0xEDE2C8))
                        .frame(width: 22, height: 18)
                        .overlay(
                            RoundedRectangle(cornerRadius: 2, style: .continuous)
                                .fill(Color(gardenHex: 0x8FBA6A).opacity(0.7))
                                .padding(3)
                        )
                        .offset(y: -10)
                }
            }
            .offset(x: 8, y: -8)
        }
    }
}

private struct LivingRoomRug: View {
    let size: CGSize

    var body: some View {
        ZStack {
            Ellipse()
                .fill(Color(gardenHex: 0xF0B8B0))
                .frame(width: size.width * 0.48, height: size.height * 0.16)
                .overlay(
                    Ellipse()
                        .stroke(Color.white.opacity(0.7), style: StrokeStyle(lineWidth: 3, dash: [3, 5]))
                        .padding(6)
                )
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color(gardenHex: 0xCFAE78))
                .frame(width: size.width * 0.22, height: size.height * 0.045)
                .overlay(alignment: .top) {
                    HStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: 2, style: .continuous)
                            .fill(Color(gardenHex: 0xE8D9B4))
                            .frame(width: 16, height: 10)
                        Circle()
                            .fill(Color.white)
                            .frame(width: 12, height: 12)
                    }
                    .offset(y: -8)
                }
                .offset(y: -6)
        }
        .position(x: size.width * 0.48, y: size.height * 0.72)
    }
}

private struct LivingRoomCat: View {
    let size: CGSize

    var body: some View {
        ZStack {
            Capsule()
                .fill(Color(gardenHex: 0xE0A060))
                .frame(width: 36, height: 18)
            Circle()
                .fill(Color(gardenHex: 0xE0A060))
                .frame(width: 16, height: 16)
                .offset(x: 14, y: -2)
            Capsule()
                .fill(Color(gardenHex: 0xD09050))
                .frame(width: 14, height: 5)
                .rotationEffect(.degrees(40))
                .offset(x: -16, y: 4)
        }
        .position(x: size.width * 0.68, y: size.height * 0.78)
    }
}

private struct LivingRoomGardener: View {
    let size: CGSize

    var body: some View {
        ZStack {
            Capsule()
                .fill(Color(gardenHex: 0x6B8F5A))
                .frame(width: 22, height: 36)
            Circle()
                .fill(Color(gardenHex: 0xF0D0B0))
                .frame(width: 16, height: 16)
                .offset(y: -22)
            Capsule()
                .fill(Color(gardenHex: 0x5A8FA8))
                .frame(width: 14, height: 10)
                .offset(x: 16, y: -4)
        }
        .position(x: size.width * 0.14, y: size.height * 0.62)
    }
}
