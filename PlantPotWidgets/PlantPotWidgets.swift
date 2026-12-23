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
        .configurationDisplayName("Plant reminder")
        .description("A friendly nudge about the plant that needs you today.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular])
    }
}

// MARK: - Palette (the app's garden colours)

private extension Color {
    init(hex value: UInt32) {
        self.init(
            .sRGB,
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255
        )
    }
}

private enum Palette {
    static let canvas = Color(hex: 0xFBF3E0)
    static let sky = Color(hex: 0xFBF1DE)
    static let grass = Color(hex: 0x98BA6C)
    static let ink = Color(hex: 0x3B2F22)
    static let inkSecondary = Color(hex: 0x6A5741)
    static let woodInk = Color(hex: 0x6E4A2C)
    static let forest = Color(hex: 0x3F6B35)
}

// MARK: - Message

/// The nudge shown on the widget: a short line about the plant that needs the user today.
private struct Nudge {
    let line: String
    let symbol: String
    let caption: String

    init(snapshot: WidgetSnapshot?, day: Date) {
        guard let snapshot, snapshot.isCurrent else {
            self.init(line: "Your garden is waiting. Come say hello today.", symbol: "leaf.fill", caption: "Open Plant Pot")
            return
        }
        guard let next = snapshot.pending.first else {
            let done = [
                "All done today. Your garden says thank you.",
                "Every plant is happy today. Nicely done."
            ]
            self.init(
                line: done[Self.pick(done.count, day: day)],
                symbol: "checkmark.circle.fill",
                caption: snapshot.reminders.isEmpty ? "Nothing due today" : "All tasks done"
            )
            return
        }
        let count = snapshot.pending.count
        let caption = count == 1 ? "1 task today" : "\(count) tasks today"
        // Only tasks about a real plant get a plant line, so the name is always one the user added.
        guard let target = snapshot.pending.first(where: { $0.plant != nil }), let plant = target.plant else {
            self.init(line: "Your fertiliser needs a look today.", symbol: next.symbol, caption: caption)
            return
        }
        let others = snapshot.pending.filter { $0.symbol == "drop" && $0.plant != nil }.count - 1
        let lines: [String]
        switch target.symbol {
        case "drop" where others > 0:
            let more = others == 1 ? "1 more plant needs" : "\(others) more plants need"
            lines = ["\(plant) and \(more) water today."]
        case "drop":
            lines = [
                "\(plant) needs water today.",
                "\(plant) is thirsty. Come give it a drink.",
                "\(plant) is waiting for you. A little water goes a long way."
            ]
        case "heart.text.square":
            lines = [
                "\(plant) is on the mend. Come check in on it today.",
                "\(plant) needs a little care today."
            ]
        default:
            lines = ["\(plant) should come inside tonight. A storm is on the way."]
        }
        self.init(line: lines[Self.pick(lines.count, day: day)], symbol: target.symbol, caption: caption)
    }

    private init(line: String, symbol: String, caption: String) {
        self.line = line
        self.symbol = symbol
        self.caption = caption
    }

    /// Same line all day, a different one tomorrow.
    private static func pick(_ count: Int, day: Date) -> Int {
        (Calendar.current.ordinality(of: .day, in: .era, for: day) ?? 0) % count
    }
}

// MARK: - View

struct ReminderWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: ReminderEntry

    private var nudge: Nudge { Nudge(snapshot: entry.snapshot, day: entry.date) }

    var body: some View {
        content
            .containerBackground(for: .widget) {
                ZStack(alignment: .bottomTrailing) {
                    LinearGradient(
                        colors: [Palette.sky, Palette.canvas, Palette.grass.opacity(0.35)],
                        startPoint: .top, endPoint: .bottom
                    )
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 120))
                        .foregroundStyle(Palette.forest.opacity(0.08))
                        .rotationEffect(.degrees(-20))
                        .offset(x: 24, y: 24)
                }
            }
    }

    @ViewBuilder
    private var content: some View {
        if family == .accessoryRectangular {
            VStack(alignment: .leading, spacing: 2) {
                Label("Plant Pot", systemImage: "leaf.fill").font(.headline)
                Text(nudge.line).font(.caption).lineLimit(2)
            }
        } else {
            card
        }
    }

    private var isSmall: Bool { family == .systemSmall }

    private var card: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 6) {
                Image(systemName: nudge.symbol)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 22, height: 22)
                    .background(Circle().fill(Palette.forest))
                Text("PLANT POT")
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .tracking(0.8)
                    .foregroundStyle(Palette.woodInk)
            }
            Spacer(minLength: 4)
            Text(nudge.line)
                .font(.system(size: isSmall ? 15 : 20, weight: .bold, design: .rounded))
                .foregroundStyle(Palette.ink)
                .lineLimit(isSmall ? 5 : 3)
                .minimumScaleFactor(0.8)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 4)
            Text(nudge.caption)
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Capsule().fill(Palette.forest))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

// MARK: - Preview

extension WidgetSnapshot {
    static let sample = WidgetSnapshot(
        name: "Arnav",
        reminders: [
            WidgetReminder(id: "1", title: "Water Aloe vera", subtitle: "Outdoor garden", symbol: "drop", isDone: false, plant: "Aloe vera"),
            WidgetReminder(id: "2", title: "Water Sage", subtitle: "Outdoor garden", symbol: "drop", isDone: false, plant: "Sage")
        ],
        updated: .now
    )
}

#Preview("Medium", as: .systemMedium) {
    PlantPotReminderWidget()
} timeline: {
    ReminderEntry(date: .now, snapshot: .sample)
}

#Preview("Small", as: .systemSmall) {
    PlantPotReminderWidget()
} timeline: {
    ReminderEntry(date: .now, snapshot: .sample)
}
