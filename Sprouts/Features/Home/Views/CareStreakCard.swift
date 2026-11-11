import SwiftUI

struct CareStreakCard: View {
    var streak: Int
    var week: [Bool]

    private let labels = ["M", "T", "W", "T", "F", "S", "S"]

    private var todayIndex: Int {
        let weekday = Calendar.current.component(.weekday, from: Date())
        return (weekday + 5) % 7
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text("\(max(streak, 0))-day care streak")
                            .font(PlantPotChrome.heading(17))
                            .foregroundColor(PlantPotChrome.ink)
                        StreakFlameGlyph()
                            .fill(PlantPotChrome.needsCare)
                            .frame(width: 12, height: 14)
                            .accessibilityHidden(true)
                    }
                    Text("Finish today's tasks to keep it growing.")
                        .font(PlantPotChrome.body(13))
                        .foregroundColor(PlantPotChrome.muted)
                }
                Spacer(minLength: 0)
            }
            weekRow
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(PlantPotChrome.card.opacity(0.94))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
        )
    }

    private var weekRow: some View {
        HStack {
            ForEach(0..<labels.count, id: \.self) { index in
                VStack(spacing: 6) {
                    Text(labels[index])
                        .font(PlantPotChrome.caption(10))
                        .foregroundColor(PlantPotChrome.muted)
                    dayDot(index)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func dayDot(_ index: Int) -> some View {
        let isFilled = index < week.count ? week[index] : false
        let isToday = index == todayIndex
        return ZStack {
            if isToday {
                Circle()
                    .stroke(PlantPotChrome.forest.opacity(0.35), lineWidth: 1.5)
                    .frame(width: 28, height: 28)
            }
            Circle()
                .fill(isFilled ? PlantPotChrome.forest : Color.clear)
                .frame(width: 22, height: 22)
                .overlay {
                    Circle()
                        .stroke(PlantPotChrome.forest.opacity(isFilled ? 0 : 0.35), lineWidth: 1.5)
                }
                .overlay {
                    if isFilled {
                        CheckGlyph()
                            .stroke(Color.white, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                            .frame(width: 10, height: 8)
                    }
                }
                .animation(.easeInOut(duration: 0.25), value: isFilled)
        }
    }
}

private struct StreakFlameGlyph: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addQuadCurve(
            to: CGPoint(x: rect.midX, y: rect.minY),
            control: CGPoint(x: rect.minX - rect.width * 0.1, y: rect.midY)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.midX, y: rect.maxY),
            control: CGPoint(x: rect.maxX + rect.width * 0.1, y: rect.midY)
        )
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
        .background(PlantPotChrome.cream)
}
