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
        VStack(alignment: .leading, spacing: SproutTheme.Space.medium) {
            HStack(spacing: SproutTheme.Space.compact) {
                ZStack {
                    Circle()
                        .fill(SproutTheme.leafBadge)
                        .frame(width: 36, height: 36)
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(SproutTheme.primary)
                }
                Text("\(max(streak, 0)) Day Care Streak!")
                    .font(SproutTheme.Typeface.heading())
                    .foregroundStyle(SproutTheme.textPrimary)
                Spacer()
                Text("Active")
                    .font(SproutTheme.Typeface.chip())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(SproutTheme.primary)
                    .clipShape(Capsule())
            }
            weekRow
        }
        .sproutCard()
    }

    private var weekRow: some View {
        VStack(spacing: SproutTheme.Space.small) {
            HStack {
                ForEach(0..<labels.count, id: \.self) { index in
                    Text(labels[index])
                        .font(SproutTheme.Typeface.micro())
                        .foregroundStyle(SproutTheme.textTertiary)
                        .frame(maxWidth: .infinity)
                }
            }
            ZStack {
                GeometryReader { proxy in
                    let inset = proxy.size.width / 14
                    Rectangle()
                        .fill(SproutTheme.leafBadge)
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
                    .stroke(SproutTheme.primary, lineWidth: 2)
                    .frame(width: 30, height: 30)
            }
            Circle()
                .fill(isFilled ? SproutTheme.primary : SproutTheme.card)
                .frame(width: 24, height: 24)
                .overlay {
                    Circle()
                        .stroke(SproutTheme.primary.opacity(isFilled ? 0 : 0.45), lineWidth: 1.5)
                }
                .overlay {
                    if isFilled {
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
        }
    }
}

#Preview {
    CareStreakCard(streak: 4, week: [true, true, true, true, false, false, false])
        .padding()
        .background(SproutTheme.background)
}
