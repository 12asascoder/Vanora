// xcode: set sdk=iOS

import SwiftUI

struct CareRemindersView: View {
    @State private var isDailyOn = true
    @State private var reminderTime = GardenTimeFormat.nineAM()
    @State private var showsTimePicker = false
    @State private var selectedIDs: Set<UUID> = Set(
        GardenMockData.reminderKinds.compactMap { kind in
            kind.startsSelected ? kind.id : nil
        }
    )

    var body: some View {
        GardenScroll {
            VStack(alignment: .leading, spacing: Theme.GardenSpace.stack) {
                GardenNavHeader(title: "Care Reminders")
                ReminderToggleRow(isOn: $isDailyOn)
                ReminderTimeRow(
                    timeText: GardenTimeFormat.clock(reminderTime),
                    onEdit: { showsTimePicker = true }
                )
                Text("REMINDER TYPES")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Theme.gardenSubtitle)
                    .padding(.top, 4)
                ForEach(GardenMockData.reminderKinds) { kind in
                    ReminderTypeRow(
                        kind: kind,
                        isSelected: selectedIDs.contains(kind.id),
                        onToggle: { toggle(kind.id) }
                    )
                }
            }
        }
        .sheet(isPresented: $showsTimePicker) {
            timePicker
        }
    }

    private var timePicker: some View {
        NavigationStack {
            DatePicker(
                "Reminder Time",
                selection: $reminderTime,
                displayedComponents: .hourAndMinute
            )
            .datePickerStyle(.wheel)
            .labelsHidden()
            .padding()
            .navigationTitle("Reminder Time")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        showsTimePicker = false
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func toggle(_ kindID: UUID) {
        if selectedIDs.contains(kindID) {
            selectedIDs.remove(kindID)
        } else {
            selectedIDs.insert(kindID)
        }
    }
}

#if DEBUG
#Preview("Care Reminders") {
    NavigationStack {
        CareRemindersView()
    }
}
#endif
