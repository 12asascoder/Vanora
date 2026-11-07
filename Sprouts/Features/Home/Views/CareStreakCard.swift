import SwiftUI

struct CareStreakCard: View {
    var streak: Int
    var week: [Bool]

    private let labels = ["M", "T", "W", "Th", "F", "S", "S"]

    private var todayIndex: Int {
        let weekday = Calendar.current.component(.weekday, from: Date())
        return (weekday + 5) % 7
    }

    var body: some View {
        GardenPanel(cornerRadius: 16) {
            VStack(alignment: .leading, spacing: SproutTheme.Space.medium) {
                HStack(spacing: SproutTheme.Space.compact) {
                    ZStack {
                        Circle()
                            .fill(Palette.sage.opacity(0.35))
                            .frame(width: 36, height: 36)
                        MiniLeafGlyph()
                            .fill(Palette.terracotta)
                            .frame(width: 14, height: 16)
                    }
                    .accessibilityHidden(true)
                    Text("\(max(streak, 0)) Day Care Streak!")
                        .font(GardenType.serifHeading(16))
                        .foregroundColor(Palette.ink)
                    Spacer()
                    Text("Active")
                        .font(GardenType.roundedCaption(11))
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Capsule().fill(Palette.terracotta))
                }
                weekRow
            }
            .padding(SproutTheme.Space.medium)
        }
    }

    private var weekRow: some View {
        VStack(spacing: SproutTheme.Space.small) {
            HStack {
                ForEach(0..<labels.count, id: \.self) { index in
                    Text(labels[index])
                        .font(GardenType.roundedCaption(10))
                        .foregroundColor(Palette.ink.opacity(0.45))
                        .frame(maxWidth: .infinity)
                }
            }
            ZStack {
                GeometryReader { proxy in
                    let inset = proxy.size.width / 14
                    Rectangle()
                        .fill(Palette.sage.opacity(0.45))
                        .frame(height: 3)
                        .padding(.horizontal, inset)
                        .frame(maxHeight: .infinity, alignment: .center)
                }
                HStack {
                    ForEach(0..<labels.count, id: \.self) { index in
                        dayDot(index)
                            .frame(maxWidth: .infinity)
                    }
                }
            }
            .frame(height: 32)
        }
    }

    private func dayDot(_ index: Int) -> some View {
        let isFilled = index < week.count ? week[index] : false
        let isToday = index == todayIndex
        return ZStack {
            if isToday {
                Circle()
                    .stroke(Palette.terracotta, lineWidth: 2)
                    .frame(width: 30, height: 30)
            }
            Circle()
                .fill(isFilled ? Palette.terracotta : Palette.cream)
                .frame(width: 24, height: 24)
                .overlay {
                    Circle()
                        .stroke(Palette.terracotta.opacity(isFilled ? 0 : 0.45), lineWidth: 1.5)
                }
                .overlay {
                    if isFilled {
                        CheckGlyph()
                            .stroke(Color.white, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                            .frame(width: 10, height: 8)
                    }
                }
        }
    }
}

private struct MiniLeafGlyph: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.minY), control: CGPoint(x: rect.minX, y: rect.midY))
        path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.maxY), control: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}

private struct CheckGlyph: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.midX - rect.width * 0.05, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        return path
    }
}

#Preview {
    CareStreakCard(streak: 4, week: [true, true, true, true, false, false, false])
        .padding()
        .background(Palette.skyTop)
}
