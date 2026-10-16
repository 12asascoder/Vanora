// xcode: set sdk=iOS

import SwiftUI

struct HomeView: View {
    @Environment(\.colorScheme) private var scheme
    var content: HomeContent
    var status: ScreenStatus
    var onRetry: () -> Void

    var body: some View {
        SproutScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    if status.isLoading {
                        ProgressView("Loading your garden")
                            .frame(maxWidth: .infinity, minHeight: 220)
                    } else if let message = status.errorMessage {
                        SproutStateMessage(
                            title: "Could not load home",
                            message: message,
                            retryTitle: "Try again",
                            onRetry: onRetry
                        )
                    } else if content.plants.isEmpty && content.tasks.isEmpty {
                        SproutStateMessage(
                            title: "No plants yet",
                            message: "When you add a plant, today's care and your streak will show up here.",
                            retryTitle: nil,
                            onRetry: nil
                        )
                    } else {
                        streakCard
                        tasksCard
                        plantsSection
                    }
                }
                .padding(Theme.pad)
                .padding(.bottom, 12)
            }
        }
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(helloLine)
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(Theme.ink(scheme))
                if content.name.isEmpty == false {
                    Text(content.name)
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(Theme.ink(scheme))
                }
                if weatherLine.isEmpty == false {
                    Text(weatherLine)
                        .font(.subheadline)
                        .foregroundStyle(Theme.muted(scheme))
                        .padding(.top, 4)
                }
            }
            Spacer()
            Image(systemName: "person.crop.circle")
                .font(.title2)
                .foregroundStyle(Theme.ink(scheme))
                .frame(width: 44, height: 44)
                .background(Theme.card(scheme), in: Circle())
                .shadow(color: .black.opacity(0.05), radius: 6, y: 2)
                .accessibilityLabel("Profile")
        }
    }

    private var helloLine: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 {
            return "Good morning,"
        }
        if hour < 17 {
            return "Good afternoon,"
        }
        return "Good evening,"
    }

    private var weatherLine: String {
        var parts: [String] = []
        if content.place.isEmpty == false || content.temperature.isEmpty == false {
            let place = content.place.isEmpty ? "" : "\(content.place) : "
            parts.append(place + content.temperature)
        }
        if content.humidity.isEmpty == false {
            parts.append("\(content.humidity) Humidity")
        }
        if content.condition.isEmpty == false {
            parts.append(content.condition)
        }
        return parts.filter { $0.isEmpty == false }.joined(separator: " · ")
    }

    private var streakCard: some View {
        SproutCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .foregroundStyle(Theme.primary)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(streakTitle)
                            .font(.headline)
                            .foregroundStyle(Theme.ink(scheme))
                        Text(streakDetail)
                            .font(.subheadline)
                            .foregroundStyle(Theme.muted(scheme))
                    }
                    Spacer()
                    Text(content.streakDays > 0 ? "Active" : "New")
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .foregroundStyle(Theme.primary)
                        .background(Theme.chip, in: Capsule())
                }
                WeekdayMarks(kept: content.streakDays, scheme: scheme)
            }
        }
    }

    private var streakTitle: String {
        if content.streakDays == 0 {
            return "No care streak yet"
        }
        return "\(content.streakDays) Day Care Streak!"
    }

    private var streakDetail: String {
        if content.streakDays == 0 {
            return "Care for a plant to start a streak."
        }
        return "You've cared for your plants \(content.streakDays) days in a row"
    }

    private var tasksCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("DAILY CARE")
                .font(.caption.weight(.bold))
                .foregroundStyle(Theme.primary)
            Text(taskTitle)
                .font(.title3.weight(.bold))
                .foregroundStyle(Theme.ink(scheme))
            Text(careLine)
                .font(.subheadline)
                .foregroundStyle(Theme.muted(scheme))
        }
        .padding(Theme.pad)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.daily, in: RoundedRectangle(cornerRadius: Theme.radius, style: .continuous))
    }

    private var taskTitle: String {
        if content.tasksLeft == 0 {
            return "No tasks left today"
        }
        return "\(content.tasksLeft) tasks left today"
    }

    private var careLine: String {
        if content.careNote.isEmpty == false {
            return content.careNote
        }
        if content.tasks.isEmpty {
            return "Nothing to do today."
        }
        return content.tasks.map(\.title).joined(separator: ", ")
    }

    private var plantsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("My Plants")
                .font(.title2.weight(.bold))
                .foregroundStyle(Theme.ink(scheme))
            ForEach(content.plants) { plant in
                plantRow(plant)
            }
        }
    }

    private func plantRow(_ plant: HomePlant) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "leaf.fill")
                .font(.title3)
                .foregroundStyle(Theme.primary)
                .frame(width: 52, height: 52)
                .background(Theme.chip, in: Circle())
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(plant.name)
                    .font(.headline)
                    .foregroundStyle(Theme.ink(scheme))
                Text(plant.detail)
                    .font(.subheadline)
                    .foregroundStyle(Theme.muted(scheme))
                if plant.alert.isEmpty == false {
                    Text(plant.alert)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.issue)
                }
            }
            Spacer()
            actionButton(plant.action)
        }
        .padding(12)
        .background(Theme.card(scheme), in: RoundedRectangle(cornerRadius: 30, style: .continuous))
        .shadow(color: .black.opacity(scheme == .dark ? 0 : 0.05), radius: 10, y: 4)
    }

    private func actionButton(_ title: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: symbol(for: title))
            Text(title)
                .font(.subheadline.weight(.bold))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 14)
        .frame(minHeight: 40)
        .background(Theme.primary, in: Capsule())
        .accessibilityLabel(title)
    }

    private func symbol(for title: String) -> String {
        let lower = title.lowercased()
        if lower.contains("move") {
            return "location"
        }
        return "drop.fill"
    }
}

private struct WeekdayMarks: View {
    var kept: Int
    var scheme: ColorScheme

    private let labels = ["M", "T", "W", "Th", "F", "S", "S"]

    var body: some View {
        HStack {
            ForEach(labels.indices, id: \.self) { index in
                VStack(spacing: 8) {
                    Text(labels[index])
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.muted(scheme))
                    mark(index)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func mark(_ index: Int) -> some View {
        let filled = index < kept
        let current = kept > 0 && index == kept - 1
        return ZStack {
            Circle()
                .fill(filled ? Theme.primary : Color.white)
                .overlay {
                    Circle().stroke(Theme.chip, lineWidth: filled ? 0 : 1.5)
                }
                .frame(width: 28, height: 28)
            if filled {
                Image(systemName: "checkmark")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
            }
        }
        .padding(3)
        .background {
            if current {
                Circle().stroke(Theme.primary.opacity(0.35), lineWidth: 3)
            }
        }
        .accessibilityLabel(filled ? "Care day kept" : "Care day open")
    }
}

#if DEBUG
#Preview("Home empty") {
    HomeView(content: .empty, status: ScreenStatus(), onRetry: {})
}

#Preview("Home loading") {
    HomeView(content: .empty, status: ScreenStatus(isLoading: true), onRetry: {})
}

#Preview("Home error") {
    HomeView(
        content: .empty,
        status: ScreenStatus(errorMessage: "The garden could not be reached."),
        onRetry: {}
    )
}
#endif
