import SwiftUI

// MARK: - Living room

/// Flat pastel living room drawn to the indoor-garden reference.
/// All positions are fractions of the scene size so it scales to any phone.
struct GardenLivingRoomArt: View {
    let size: CGSize
    let weather: GardenWeatherMood
    var isNight = false
    let time: Double

    var body: some View {
        ZStack(alignment: .topLeading) {
            RoomShell(size: size)
            RoomWindow(size: size, weather: weather, isNight: isNight, time: time)
            if !isNight {
                RoomLightBeam(size: size)
            }
            RoomHangingBracket(size: size)
            RoomWallShelf(size: size)
            RoomPlantStand(size: size)
            RoomTelevision(size: size)
            RoomSofa(size: size)
            RoomRug(size: size)
            RoomCoffeeTable(size: size)
        }
        .frame(width: size.width, height: size.height)
        // Evening light: the room dims a little; the window shows the night sky.
        .colorMultiply(isNight ? Color(gardenHex: 0xC9C5DA) : .white)
        .animation(.easeInOut(duration: 1.2), value: isNight)
        .allowsHitTesting(false)
    }
}

extension View {
    /// Frames the view to a fractional rect of `size` and positions it there.
    func roomRect(
        _ minX: CGFloat, _ minY: CGFloat, _ maxX: CGFloat, _ maxY: CGFloat, in size: CGSize
    ) -> some View {
        frame(width: (maxX - minX) * size.width, height: (maxY - minY) * size.height)
            .position(x: (minX + maxX) / 2 * size.width, y: (minY + maxY) / 2 * size.height)
    }
}

enum RoomInk {
    static let wallTop = Color(gardenHex: 0xFBF1E3)
    static let wallLow = Color(gardenHex: 0xF4E0C6)
    static let floorTop = Color(gardenHex: 0xEFC496)
    static let floorLow = Color(gardenHex: 0xE8B27C)
    static let plank = Color(gardenHex: 0xF6D3A8)
    static let wood = Color(gardenHex: 0xD7A36B)
    static let woodDark = Color(gardenHex: 0xBF8752)
    static let woodDeep = Color(gardenHex: 0xA8743F)
    static let mint = Color(gardenHex: 0xA9CFBA)
    static let mintDark = Color(gardenHex: 0x94C1A9)
    static let peach = Color(gardenHex: 0xF1A98A)
    static let cream = Color(gardenHex: 0xFCF7EE)
    static let rug = Color(gardenHex: 0xF3B9A7)
    static let frame = Color(gardenHex: 0xFFF9F0)
    /// Floor starts here (fraction of height).
    static let floorY: CGFloat = 0.655
}

// MARK: - Shell

private struct RoomShell: View {
    let size: CGSize

    var body: some View {
        let floorTop = size.height * RoomInk.floorY
        ZStack(alignment: .topLeading) {
            LinearGradient(colors: [RoomInk.wallTop, RoomInk.wallLow], startPoint: .top, endPoint: .bottom)
                .frame(width: size.width, height: floorTop)
            LinearGradient(colors: [RoomInk.floorTop, RoomInk.floorLow], startPoint: .top, endPoint: .bottom)
                .frame(width: size.width, height: size.height - floorTop)
                .offset(y: floorTop)
            Canvas { context, canvas in
                drawPlanks(in: &context, canvas: canvas, floorTop: floorTop)
            }
            Rectangle()
                .fill(Color(gardenHex: 0xE4BE8F))
                .frame(width: size.width, height: 5)
                .offset(y: floorTop - 2)
        }
    }

    private func drawPlanks(in context: inout GraphicsContext, canvas: CGSize, floorTop: CGFloat) {
        let rows = 7
        let depth = canvas.height - floorTop
        func rowY(_ row: Int) -> CGFloat {
            let progress = CGFloat(row) / CGFloat(rows)
            return floorTop + depth * (progress * progress * 0.6 + progress * 0.4)
        }
        for row in 0...rows {
            let lineY = rowY(row)
            var line = Path()
            line.move(to: CGPoint(x: 0, y: lineY))
            line.addLine(to: CGPoint(x: canvas.width, y: lineY))
            context.stroke(line, with: .color(RoomInk.plank.opacity(0.75)), lineWidth: 1.2)
            guard row < rows else { continue }
            let shift: CGFloat = row.isMultiple(of: 2) ? 0.17 : 0
            for seam in 0..<3 {
                let seamX = canvas.width * (CGFloat(seam) / 3 + shift)
                var cut = Path()
                cut.move(to: CGPoint(x: seamX, y: lineY))
                cut.addLine(to: CGPoint(x: seamX, y: rowY(row + 1)))
                context.stroke(cut, with: .color(RoomInk.plank.opacity(0.5)), lineWidth: 1)
            }
        }
    }
}

// MARK: - Window

private struct RoomWindow: View {
    let size: CGSize
    let weather: GardenWeatherMood
    var isNight = false
    let time: Double

    var body: some View {
        let glass = CGRect(
            x: size.width * 0.425, y: size.height * 0.22,
            width: size.width * 0.385, height: size.height * 0.272
        )
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(RoomInk.frame)
                .shadow(color: Color(gardenHex: 0xB98A5A).opacity(0.18), radius: 6, y: 3)
                .roomRect(0.41, 0.211, 0.825, 0.5, in: size)
            // Only the sky and today's weather show through the glass.
            ZStack {
                LinearGradient(colors: skyColors, startPoint: .top, endPoint: .bottom)
                if isNight, weather == .sunny || weather == .cloudy {
                    GardenNightSky(size: glass.size, time: time)
                }
                // By day this draws the sun; at night only clouds and rain.
                if !isNight || weather != .sunny {
                    GardenWindowWeather(size: glass.size, weather: weather, time: time)
                }
                Rectangle().fill(RoomInk.frame).frame(width: 6)
            }
            .frame(width: glass.width, height: glass.height)
            .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))
            .position(x: glass.midX, y: glass.midY)
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(Color(gardenHex: 0xF6E6CC))
                .overlay(alignment: .bottom) {
                    Rectangle().fill(Color(gardenHex: 0xE5CDA8)).frame(height: 3)
                }
                .roomRect(0.395, 0.497, 0.84, 0.512, in: size)
        }
    }

    private var skyColors: [Color] {
        if isNight {
            return [Color(gardenHex: 0x18223F), Color(gardenHex: 0x2E3F66)]
        }
        switch weather {
        case .sunny:
            return [Color(gardenHex: 0xCFE6F1), Color(gardenHex: 0xE9F3EA)]
        case .cloudy:
            return [Color(gardenHex: 0xD3DCE3), Color(gardenHex: 0xE6ECE6)]
        case .rainy:
            return [Color(gardenHex: 0xAFC0CD), Color(gardenHex: 0xCBD7D6)]
        case .stormy:
            return [Color(gardenHex: 0x6F7C8C), Color(gardenHex: 0x9AA6A8)]
        }
    }
}

/// Soft daylight falling from the window across the floor.
private struct RoomLightBeam: View {
    let size: CGSize

    var body: some View {
        Path { path in
            path.move(to: CGPoint(x: size.width * 0.44, y: size.height * RoomInk.floorY))
            path.addLine(to: CGPoint(x: size.width * 0.80, y: size.height * RoomInk.floorY))
            path.addLine(to: CGPoint(x: size.width * 0.92, y: size.height * 0.84))
            path.addLine(to: CGPoint(x: size.width * 0.24, y: size.height * 0.84))
            path.closeSubpath()
        }
        .fill(
            LinearGradient(
                colors: [Color.white.opacity(0.32), Color.white.opacity(0)],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
}

// MARK: - Wall pieces

private struct RoomHangingBracket: View {
    let size: CGSize

    var body: some View {
        ZStack(alignment: .topLeading) {
            Path { path in
                let top = CGPoint(x: size.width * 0.905, y: size.height * 0.226)
                for endX in [0.865, 0.905, 0.945] {
                    path.move(to: top)
                    path.addLine(to: CGPoint(x: size.width * endX, y: size.height * 0.322))
                }
            }
            .stroke(Color(gardenHex: 0xB98E63), lineWidth: 1.2)
            Capsule().fill(RoomInk.woodDark).roomRect(0.855, 0.214, 1.02, 0.226, in: size)
            Circle().fill(RoomInk.woodDeep).roomRect(0.85, 0.21, 0.875, 0.231, in: size)
            Rectangle().fill(RoomInk.woodDeep).roomRect(0.985, 0.205, 1.0, 0.24, in: size)
        }
    }
}

private struct RoomWallShelf: View {
    let size: CGSize

    var body: some View {
        ZStack(alignment: .topLeading) {
            bracket(atX: 0.085)
            bracket(atX: 0.31)
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(RoomInk.wood)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(RoomInk.woodDark).frame(height: size.height * 0.006)
                }
                .roomRect(0.035, 0.372, 0.365, 0.386, in: size)
        }
    }

    private func bracket(atX minX: CGFloat) -> some View {
        Path { path in
            path.move(to: CGPoint(x: size.width * minX, y: size.height * 0.386))
            path.addLine(to: CGPoint(x: size.width * (minX + 0.035), y: size.height * 0.386))
            path.addLine(to: CGPoint(x: size.width * minX, y: size.height * 0.41))
            path.closeSubpath()
        }
        .fill(RoomInk.woodDark)
    }
}

private struct RoomPlantStand: View {
    let size: CGSize

    var body: some View {
        ZStack(alignment: .topLeading) {
            Rectangle().fill(RoomInk.woodDark).roomRect(0.845, 0.41, 0.858, 0.66, in: size)
            Rectangle().fill(RoomInk.woodDark).roomRect(0.972, 0.41, 0.985, 0.66, in: size)
            board(atY: 0.452)
            board(atY: 0.547)
            board(atY: 0.642)
        }
    }

    private func board(atY minY: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 2, style: .continuous)
            .fill(RoomInk.wood)
            .overlay(alignment: .bottom) {
                Rectangle().fill(RoomInk.woodDark).frame(height: 2)
            }
            .roomRect(0.835, minY, 0.995, minY + 0.01, in: size)
    }
}

// MARK: - Furniture

private struct RoomTelevision: View {
    let size: CGSize

    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(RoomInk.wood)
                .overlay(alignment: .top) {
                    Rectangle().fill(RoomInk.woodDark).frame(height: 5)
                }
                .overlay {
                    Rectangle().fill(RoomInk.woodDark.opacity(0.6)).frame(width: 1.5).padding(.vertical, 8)
                }
                .overlay {
                    HStack(spacing: size.width * 0.03) {
                        Capsule().fill(RoomInk.woodDeep).frame(width: 3, height: size.height * 0.018)
                        Capsule().fill(RoomInk.woodDeep).frame(width: 3, height: size.height * 0.018)
                    }
                }
                .roomRect(0.03, 0.572, 0.35, 0.655, in: size)
            Rectangle().fill(RoomInk.woodDeep).roomRect(0.05, 0.655, 0.065, 0.668, in: size)
            Rectangle().fill(RoomInk.woodDeep).roomRect(0.315, 0.655, 0.33, 0.668, in: size)
            Rectangle().fill(Color(gardenHex: 0x2C2C30)).roomRect(0.18, 0.553, 0.2, 0.566, in: size)
            Capsule().fill(Color(gardenHex: 0x2C2C30)).roomRect(0.13, 0.564, 0.25, 0.571, in: size)
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(Color(gardenHex: 0x26272B))
                .overlay { screen.padding(5) }
                .roomRect(0.035, 0.443, 0.345, 0.556, in: size)
        }
    }

    private var screen: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let height = proxy.size.height
            ZStack(alignment: .topLeading) {
                Color(gardenHex: 0x334039)
                Ellipse()
                    .fill(Color(gardenHex: 0x4E7A52))
                    .frame(width: width * 1.6, height: height * 0.8)
                    .position(x: width * 0.3, y: height)
                Ellipse()
                    .fill(Color(gardenHex: 0x3D6743))
                    .frame(width: width * 1.4, height: height * 0.6)
                    .position(x: width * 0.95, y: height * 1.08)
                Circle()
                    .fill(Color(gardenHex: 0xD9D2B8))
                    .frame(width: width * 0.06, height: width * 0.06)
                    .position(x: width * 0.8, y: height * 0.22)
            }
            .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))
        }
    }
}

private struct RoomSofa: View {
    let size: CGSize

    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(RoomInk.mintDark)
                .roomRect(0.385, 0.532, 0.81, 0.62, in: size)
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(RoomInk.mint)
                .roomRect(0.385, 0.6, 0.81, 0.655, in: size)
            Rectangle()
                .fill(RoomInk.mintDark.opacity(0.7))
                .roomRect(0.596, 0.604, 0.6, 0.65, in: size)
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(RoomInk.mint)
                .roomRect(0.36, 0.568, 0.43, 0.66, in: size)
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(RoomInk.mint)
                .roomRect(0.765, 0.568, 0.835, 0.66, in: size)
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(RoomInk.peach)
                .overlay {
                    Rectangle().fill(Color.white.opacity(0.35)).frame(height: 2).rotationEffect(.degrees(-35))
                }
                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                .rotationEffect(.degrees(-6))
                .roomRect(0.44, 0.565, 0.545, 0.617, in: size)
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(RoomInk.cream)
                .rotationEffect(.degrees(5))
                .roomRect(0.64, 0.565, 0.745, 0.617, in: size)
        }
    }
}

private struct RoomRug: View {
    let size: CGSize

    var body: some View {
        Ellipse()
            .fill(RoomInk.rug)
            .overlay(
                Ellipse()
                    .stroke(Color.white.opacity(0.85), style: StrokeStyle(lineWidth: 2, dash: [5, 5]))
                    .padding(size.width * 0.03)
            )
            .roomRect(0.11, 0.735, 0.93, 0.86, in: size)
    }
}

private struct RoomCoffeeTable: View {
    let size: CGSize

    var body: some View {
        ZStack(alignment: .topLeading) {
            Rectangle().fill(RoomInk.woodDeep).roomRect(0.42, 0.768, 0.434, 0.815, in: size)
            Rectangle().fill(RoomInk.woodDeep).roomRect(0.74, 0.768, 0.754, 0.815, in: size)
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(RoomInk.wood)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(RoomInk.woodDark).frame(height: 4)
                }
                .roomRect(0.39, 0.754, 0.785, 0.772, in: size)
            RoundedRectangle(cornerRadius: 1.5).fill(Color(gardenHex: 0x9CC3A3))
                .roomRect(0.44, 0.743, 0.535, 0.753, in: size)
            RoundedRectangle(cornerRadius: 1.5).fill(Color(gardenHex: 0xF1B79C))
                .roomRect(0.45, 0.735, 0.525, 0.744, in: size)
            RoundedRectangle(cornerRadius: 2).fill(Color.white)
                .roomRect(0.57, 0.733, 0.605, 0.754, in: size)
            Circle().stroke(Color.white, lineWidth: 2)
                .roomRect(0.6, 0.737, 0.62, 0.748, in: size)
        }
    }
}
