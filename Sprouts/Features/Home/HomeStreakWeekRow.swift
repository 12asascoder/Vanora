// xcode: set sdk=iOS

import SwiftUI

struct HomeStreakWeekRow: View {
    var completedDays: Int
    var todayIndex: Int

    private let labels = ["M", "T", "W", "Th", "F", "S", "S"]

    var body: some View {
        VStack(spacing: Theme.GardenSpace.tight) {
            HStack {
                ForEach(labels.indices, id: \.self) { index in
                    Text(labels[index])
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.gardenSubtitle)
                        .frame(maxWidth: .infinity)
                }
            }
            marks
        }
    }

    private var marks: some View {
        ZStack {
            band
            HStack {
                ForEach(labels.indices, id: \.self) { index in
                    dayMark(index)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .frame(height: 40)
    }

    private var band: some View {
        GeometryReader { geo in
            let slot = geo.size.width / CGFloat(labels.count)
            let count = max(completedDays - 1, 0)
            Capsule()
                .fill(Theme.gardenBand)
                .frame(width: slot * CGFloat(count) + 8, height: 12)
                .position(
                    x: slot * CGFloat(completedDays) / 2.0,
                    y: geo.size.height / 2.0
                )
        }
    }

    private func dayMark(_ index: Int) -> some View {
        let isFilled = index < completedDays
        let isToday = index == todayIndex
        return ZStack {
            Circle()
                .fill(fillColor(isFilled: isFilled, isToday: isToday))
                .overlay {
                    if isFilled == false {
                        Circle().stroke(Theme.gardenEmptyDot, lineWidth: 1.5)
                    }
                }
                .frame(width: Theme.GardenSize.streakDot, height: Theme.GardenSize.streakDot)
            if isFilled {
                Image(systemName: "checkmark")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.white)
            } else {
                Circle()
                    .fill(Theme.gardenEmptyDot)
                    .frame(width: 6, height: 6)
            }
        }
        .padding(3)
        .overlay {
            if isToday {
                Circle().stroke(Theme.gardenPrimary, lineWidth: 2.5)
            }
        }
        .accessibilityLabel(isFilled ? "Care day kept" : "Care day open")
    }

    private func fillColor(isFilled: Bool, isToday: Bool) -> Color {
        if isToday {
            return Theme.gardenMutedGreen
        }
        if isFilled {
            return Theme.gardenPrimary
        }
        return Theme.gardenCard
    }
}
