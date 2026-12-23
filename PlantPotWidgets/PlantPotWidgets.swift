import SwiftUI
import WidgetKit

// MARK: - Timeline

struct ReminderEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetSnapshot?
}

struct ReminderProvider: TimelineProvider {
    func placeholder(in context: Context) -> ReminderEntry {
        ReminderEntry(date: .now, snapshot: .sample)
    }

    func getSnapshot(in context: Context, completion: @escaping @Sendable (ReminderEntry) -> Void) {
        completion(ReminderEntry(date: .now, snapshot: context.isPreview ? .sample : WidgetSnapshot.load()))
    }

    func getTimeline(in context: Context, completion: @escaping @Sendable (Timeline<ReminderEntry>) -> Void) {
        let entry = ReminderEntry(date: .now, snapshot: WidgetSnapshot.load())
        // The app reloads the widget on every change; this only covers the day rolling over.
        let tomorrow = Calendar.current.startOfDay(for: .now).addingTimeInterval(24 * 60 * 60)
        completion(Timeline(entries: [entry], policy: .after(tomorrow)))
    }
}

// MARK: - Widget

@main
struct PlantPotReminderWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetShared.kind, provider: ReminderProvider()) { entry in
            ReminderWidgetView(entry: entry)
        }
        .configurationDisplayName("Plant reminders")
        .description("Today's care reminders for your plants.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular])
    }
}

// MARK: - Views

private enum Palette {
    static let forest = Color(red: 0.18, green: 0.35, blue: 0.24)
    static let cream = Color(red: 0.98, green: 0.97, blue: 0.93)
    static let ink = Color(red: 0.12, green: 0.17, blue: 0.14)
    static let muted = Color(red: 0.12, green: 0.17, blue: 0.14).opacity(0.6)
}

struct ReminderWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: ReminderEntry

    private var snapshot: WidgetSnapshot? {
        entry.snapshot?.isCurrent == true ? entry.snapshot : nil
    }

    var body: some View {
        content
            .containerBackground(for: .widget) { Palette.cream }
    }

    @ViewBuilder
    private var content: some View {
        switch family {
        case .accessoryRectangular:
            lockScreen
        case .systemSmall:
            small
        default:
            medium
        }
    }

    private var small: some View {
        VStack(alignment: .leading, spacing: 6) {
            header
            if let snapshot, snapshot.reminders.isEmpty == false {
                ForEach(snapshot.pending.prefix(2)) { reminder in
                    row(reminder, showsSubtitle: false)
                }
                if snapshot.pending.isEmpty {
                    Text("All done today")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Palette.ink)
                }
            } else {
                emptyText
            }
            Spacer(minLength: 0)
        }
    }

    private var medium: some View {
        VStack(alignment: .leading, spacing: 8) {
            header
            if let snapshot, snapshot.reminders.isEmpty == false {
                ForEach(snapshot.reminders.prefix(4)) { reminder in
                    row(reminder, showsSubtitle: true)
                }
            } else {
                emptyText
            }
            Spacer(minLength: 0)
        }
    }

    private var lockScreen: some View {
        VStack(alignment: .leading, spacing: 2) {
            Label(headline, systemImage: "leaf.fill")
                .font(.headline)
            if let next = snapshot?.pending.first {
                Text(next.title).font(.caption)
            } else {
                Text(snapshot == nil ? "Open Plant Pot" : "All done today").font(.caption)
            }
        }
    }

    private var header: some View {
        HStack(spacing: 6) {
            Image(systemName: "leaf.fill").foregroundStyle(Palette.forest)
            Text(headline)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Palette.forest)
        }
    }

    private var headline: String {
        guard let snapshot else {
            return "Plant Pot"
        }
        let count = snapshot.pending.count
        return count == 0 ? "All done" : "\(count) to do today"
    }

    private var emptyText: some View {
        Text(snapshot == nil ? "Open Plant Pot to see today's reminders." : "No reminders today.")
            .font(.system(size: 13))
            .foregroundStyle(Palette.muted)
    }

    private func row(_ reminder: WidgetReminder, showsSubtitle: Bool) -> some View {
        HStack(spacing: 8) {
            Image(systemName: reminder.isDone ? "checkmark.circle.fill" : reminder.symbol)
                .font(.system(size: 14))
                .foregroundStyle(reminder.isDone ? Palette.forest : Palette.ink)
                .frame(width: 20)
            VStack(alignment: .leading, spacing: 0) {
                Text(reminder.title)
                    .font(.system(size: 13, weight: .semibold))
                    .strikethrough(reminder.isDone)
                    .foregroundStyle(reminder.isDone ? Palette.muted : Palette.ink)
                    .lineLimit(1)
                if showsSubtitle {
                    Text(reminder.subtitle)
                        .font(.system(size: 11))
                        .foregroundStyle(Palette.muted)
                        .lineLimit(1)
                }
            }
        }
    }
}

// MARK: - Preview

extension WidgetSnapshot {
    static let sample = WidgetSnapshot(
        name: "Riya",
        reminders: [
            WidgetReminder(id: "1", title: "Water Money plant", subtitle: "Balcony · due every day", symbol: "drop", isDone: false),
            WidgetReminder(id: "2", title: "Check-in · Basil", subtitle: "Day 3 of 7", symbol: "heart.text.square", isDone: false),
            WidgetReminder(id: "3", title: "Water Snake plant", subtitle: "Living room · due every day", symbol: "drop", isDone: true)
        ],
        updated: .now
    )
}

#Preview("Medium", as: .systemMedium) {
    PlantPotReminderWidget()
} timeline: {
    ReminderEntry(date: .now, snapshot: .sample)
}
