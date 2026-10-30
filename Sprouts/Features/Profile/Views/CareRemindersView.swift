import SwiftUI

struct CareRemindersView: View {
    @Bindable var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var time = Date()

    var body: some View {
        VStack(alignment: .leading, spacing: SproutTheme.Space.medium) {
            SproutScreenHeader(title: "Care Reminders") { dismiss() }
            toggleRow
            timeRow
            Text("REMINDER TYPES")
                .font(SproutTheme.Typeface.chip())
                .foregroundStyle(SproutTheme.textTertiary)
                .padding(.horizontal, SproutTheme.Space.screen)
            typeRow("drop.fill", "Watering", "Soil moisture inspection", $store.reminders.wateringOn)
            typeRow("plus", "Fertilizing", "Nutrient replenishment", $store.reminders.fertilizingOn)
            typeRow("scissors", "General Plant Care", "Pruning, misting & rotating", $store.reminders.generalCareOn)
            Spacer()
        }
        .sproutScreen()
        .sproutHideNavBar()
        .sproutInteractivePop()
        .onAppear { syncPicker() }
        .onChange(of: store.reminders) { _, _ in
            Task { await store.applyReminders() }
        }
        .onChange(of: time) { _, newValue in
            let components = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            store.reminders.hour = components.hour ?? 9
            store.reminders.minute = components.minute ?? 0
        }
    }

    private var toggleRow: some View {
        HStack {
            Image(systemName: "bell.fill")
                .foregroundStyle(SproutTheme.primary)
            Text("Daily Reminder")
                .font(SproutTheme.Typeface.heading())
                .foregroundStyle(SproutTheme.textPrimary)
            Spacer()
            Toggle("", isOn: $store.reminders.isEnabled)
                .labelsHidden()
                .tint(SproutTheme.primary)
        }
        .padding()
        .background(SproutTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: SproutTheme.Radius.card, style: .continuous))
        .padding(.horizontal, SproutTheme.Space.screen)
    }

    private var timeRow: some View {
        HStack {
            Image(systemName: "clock.fill")
                .foregroundStyle(SproutTheme.primary)
            Text("Reminder Time")
                .font(SproutTheme.Typeface.heading())
                .foregroundStyle(SproutTheme.textPrimary)
            Spacer()
            DatePicker("", selection: $time, displayedComponents: .hourAndMinute)
                .labelsHidden()
        }
        .padding()
        .background(SproutTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: SproutTheme.Radius.card, style: .continuous))
        .padding(.horizontal, SproutTheme.Space.screen)
    }

    private func typeRow(
        _ symbol: String,
        _ title: String,
        _ subtitle: String,
        _ isOn: Binding<Bool>
    ) -> some View {
        HStack {
            Image(systemName: symbol)
                .foregroundStyle(SproutTheme.primary)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(SproutTheme.Typeface.heading())
                    .foregroundStyle(SproutTheme.textPrimary)
                Text(subtitle)
                    .font(SproutTheme.Typeface.caption())
                    .foregroundStyle(SproutTheme.textSecondary)
            }
            Spacer()
            if title == "Fertilizing" {
                Button {
                    isOn.wrappedValue.toggle()
                } label: {
                    Image(systemName: isOn.wrappedValue ? "checkmark.circle.fill" : "plus")
                        .foregroundStyle(SproutTheme.primary)
                }
            } else {
                Image(systemName: isOn.wrappedValue ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(SproutTheme.primary)
                    .onTapGesture { isOn.wrappedValue.toggle() }
            }
        }
        .padding()
        .background(SproutTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: SproutTheme.Radius.card, style: .continuous))
        .padding(.horizontal, SproutTheme.Space.screen)
    }

    private func syncPicker() {
        var components = DateComponents()
        components.hour = store.reminders.hour
        components.minute = store.reminders.minute
        time = Calendar.current.date(from: components) ?? Date()
        Task { await store.notificationService.requestAuthorization() }
    }
}

#Preview {
    CareRemindersView(store: .preview)
}
