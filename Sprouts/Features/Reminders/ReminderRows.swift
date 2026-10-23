// xcode: set sdk=iOS

import SwiftUI

struct ReminderToggleRow: View {
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 12) {
            icon("bell.fill")
            Text("Daily Reminder")
                .font(.headline.weight(.semibold))
                .foregroundStyle(Theme.gardenInk)
            Spacer()
            Toggle("Daily Reminder", isOn: $isOn)
                .labelsHidden()
                .tint(Theme.gardenPrimary)
        }
        .padding(14)
        .background(cardShape)
    }

    private func icon(_ name: String) -> some View {
        Image(systemName: name)
            .font(.body.weight(.semibold))
            .foregroundStyle(Theme.gardenPrimary)
            .frame(width: 36, height: 36)
            .background(Theme.gardenIconFill, in: Circle())
            .accessibilityHidden(true)
    }

    private var cardShape: some View {
        Capsule().fill(Theme.gardenCard)
    }
}

struct ReminderTimeRow: View {
    var timeText: String
    var onEdit: () -> Void

    var body: some View {
        Button(action: onEdit) {
            HStack(spacing: 12) {
                Image(systemName: "clock.fill")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.gardenPrimary)
                    .frame(width: 36, height: 36)
                    .background(Theme.gardenIconFill, in: Circle())
                    .accessibilityHidden(true)
                Text("Reminder Time")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(Theme.gardenInk)
                Spacer()
                Text(timeText)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.gardenInk)
                Image(systemName: "pencil")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.gardenInk)
            }
            .padding(14)
            .background(Capsule().fill(Theme.gardenCard))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Reminder time \(timeText)")
    }
}

struct ReminderTypeRow: View {
    var kind: ReminderKind
    var isSelected: Bool
    var onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 12) {
                Image(systemName: kind.symbolName)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.gardenPrimary)
                    .frame(width: 36, height: 36)
                    .background(Theme.gardenIconFill, in: Circle())
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(kind.title)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(Theme.gardenInk)
                    Text(kind.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(Theme.gardenSubtitle)
                }
                Spacer()
                trailingControl
            }
            .padding(14)
            .background(Capsule().fill(Theme.gardenCard))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    @ViewBuilder
    private var trailingControl: some View {
        if isSelected {
            Image(systemName: "checkmark")
                .font(.caption.weight(.bold))
                .foregroundStyle(Color.white)
                .frame(width: 26, height: 26)
                .background(Theme.gardenPrimary, in: Circle())
        } else {
            Image(systemName: "plus")
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.gardenInk)
        }
    }
}
