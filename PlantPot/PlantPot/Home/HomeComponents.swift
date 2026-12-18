import SwiftUI

// MARK: - Streak

/// "4-day care streak" with this week's days.
struct StreakCard: View {
    let streak: Int
    let days: [StreakDay]
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "flame.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(Color(gardenHex: 0xC8694A))
                    .frame(width: 40, height: 40)
                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color(gardenHex: 0xFBE3D3)))
                    .symbolEffect(.bounce, value: streak)
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(streak)-day care streak")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(GardenPalette.ink)
                        .contentTransition(.numericText())
                    Text(subtitle)
                        .font(.system(size: 13))
                        .foregroundStyle(GardenPalette.inkSecondary)
                }
            }
            HStack {
                ForEach(Array(days.enumerated()), id: \.offset) { _, day in
                    VStack(spacing: 6) {
                        Text(day.letter)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(GardenPalette.inkSecondary)
                        dayMark(day)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(GardenPalette.surface))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(GardenPalette.border, lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
    }

    private func dayMark(_ day: StreakDay) -> some View {
        ZStack {
            Circle()
                .fill(day.isDone ? GardenPalette.forest : Color.clear)
            Circle()
                .strokeBorder(
                    day.isToday ? GardenPalette.forest : GardenPalette.wood.opacity(0.35),
                    lineWidth: day.isDone ? 0 : (day.isToday ? 2.5 : 2)
                )
            if day.isDone {
                Image(systemName: "checkmark")
                    .font(.system(size: 13, weight: .heavy))
                    .foregroundStyle(GardenPalette.surface)
            }
        }
        .frame(width: 32, height: 32)
        .animation(.spring(response: 0.35, dampingFraction: 0.6), value: day.isDone)
    }
}

// MARK: - Task row

/// One of today's tasks with a tick button.
struct TaskRow: View {
    let task: CareTask
    let isDone: Bool
    let onToggle: () -> Void
    var onDetails: (() -> Void)?

    private var isStorm: Bool {
        if case .storm = task.kind {
            return true
        }
        return false
    }

    var body: some View {
        HStack(spacing: 12) {
            icon
            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .font(.system(size: 17, weight: .semibold))
                    .strikethrough(isDone)
                    .foregroundStyle(isDone ? GardenPalette.inkTertiary : GardenPalette.ink)
                Text(task.subtitle)
                    .font(.system(size: 13))
                    .foregroundStyle(GardenPalette.inkSecondary)
                if let onDetails {
                    Button("Where to?", action: onDetails)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(GardenPalette.water)
                }
            }
            Spacer(minLength: 4)
            Button(action: onToggle) {
                OptionTick(isOn: isDone, diameter: 30)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isDone ? "Mark \(task.title) as not done" : "Mark \(task.title) as done")
        }
        .padding(.vertical, 10)
        .padding(.leading, 10)
        .padding(.trailing, 6)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(GardenPalette.surface))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(isStorm ? GardenPalette.water.opacity(0.3) : GardenPalette.border, lineWidth: 1)
        )
        .opacity(isDone ? 0.75 : 1)
    }

    @ViewBuilder private var icon: some View {
        if let artName = task.artName {
            GardenPlantThumbnail(artName: artName, side: 48)
        } else {
            Image(systemName: task.symbol)
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(isStorm ? GardenPalette.water : Color(gardenHex: 0x8E3F27))
                .frame(width: 48, height: 48)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(isStorm ? GardenPalette.waterSoft : Color(gardenHex: 0xF6DACE))
                )
        }
    }
}

// MARK: - Empty

/// Shown on Home before the first plant is added.
struct HomeEmptyCard: View {
    let onAddPlant: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "leaf")
                .font(.system(size: 26, weight: .semibold))
                .foregroundStyle(GardenPalette.forest)
                .frame(width: 64, height: 64)
                .background(Circle().fill(GardenPalette.sageSoft))
            Text("No tasks yet")
                .font(GardenFont.rounded(19))
                .foregroundStyle(GardenPalette.ink)
            Text("Add your first plant and we’ll plan its watering, feeding and check-ins here.")
                .font(.system(size: 15))
                .foregroundStyle(GardenPalette.inkSecondary)
                .multilineTextAlignment(.center)
            Button("Add a plant", action: onAddPlant)
                .buttonStyle(SetupButtonStyle(height: 48))
                .padding(.top, 4)
        }
        .padding(22)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(GardenPalette.surface))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(GardenPalette.border, lineWidth: 1)
        )
    }
}

// MARK: - Storm

/// Where to move outdoor plants before tonight's storm.
struct StormSheet: View {
    let app: AppModel

    @Environment(\.dismiss) private var dismiss
    @State private var moved: Set<String> = []

    private var exposed: [GardenPlant] { app.plants.filter(\.isOutdoors) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Tonight · 9 pm to 3 am")
                        .gardenEyebrow()
                    Text("Heavy rain and wind")
                        .font(GardenFont.rounded(28))
                        .foregroundStyle(GardenPalette.ink)
                    Text(
                        "These plants are outdoors and could get waterlogged or knocked over. "
                            + "Tick each one once it’s moved."
                    )
                        .font(.system(size: 15))
                        .foregroundStyle(GardenPalette.inkSecondary)
                    plantChecklist
                    SetupNotice(
                        symbol: "drop",
                        text: Text("We’ve paused tomorrow’s watering for outdoor plants. The rain will do it.")
                    )
                }
                .padding(20)
            }
            .background(GardenPalette.canvas)
            .safeAreaInset(edge: .bottom) {
                Button(moved.count == exposed.count ? "Plants are safe" : "Tick each plant once moved") {
                    if let task = app.todaysTasks.first(where: { $0.id == "storm" }), !app.isDone(task) {
                        app.toggle(task)
                    }
                    dismiss()
                }
                .buttonStyle(SetupButtonStyle())
                .disabled(moved.count < exposed.count)
                .padding(20)
                .background(GardenPalette.canvas)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private var plantChecklist: some View {
        ForEach(exposed) { plant in
            Button {
                if moved.contains(plant.id) {
                    moved.remove(plant.id)
                } else {
                    moved.insert(plant.id)
                }
            } label: {
                ChoiceRow(
                    artName: plant.gardenArtName,
                    title: plant.name,
                    subtitle: "\(plant.spot) → under the roof",
                    isOn: moved.contains(plant.id)
                )
            }
            .buttonStyle(GardenPressStyle())
        }
    }
}

// MARK: - Previews

#Preview("Home components") {
    ScrollView {
        VStack(spacing: 16) {
            StreakCard(
                streak: 4,
                days: [
                    StreakDay(letter: "M", isDone: true, isToday: false),
                    StreakDay(letter: "T", isDone: true, isToday: false),
                    StreakDay(letter: "W", isDone: true, isToday: false),
                    StreakDay(letter: "T", isDone: false, isToday: true),
                    StreakDay(letter: "F", isDone: false, isToday: false),
                    StreakDay(letter: "S", isDone: false, isToday: false),
                    StreakDay(letter: "S", isDone: false, isToday: false)
                ],
                subtitle: "Keep going — small daily care adds up."
            )
            HomeEmptyCard(onAddPlant: {})
        }
        .padding()
    }
    .background(GardenPalette.canvas)
}
