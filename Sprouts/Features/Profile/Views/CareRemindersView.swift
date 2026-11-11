import SwiftUI

struct CareRemindersView: View {
    @Bindable var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var morning = Date()
    @State private var evening = Date()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SproutScreenHeader(title: "Care reminders") { dismiss() }
                toggleCard("Daily reminder", "bell.fill", $store.reminders.isEnabled)
                timeCard
                Text("REMINDER TYPES")
                    .font(PlantPotChrome.caption(11))
                    .foregroundColor(PlantPotChrome.muted)
                    .tracking(0.6)
                    .padding(.horizontal, SproutTheme.Space.screen)
                toggleCard("Watering", "drop.fill", $store.reminders.wateringOn)
                toggleCard("Feeding", "leaf.fill", $store.reminders.fertilizingOn)
                toggleCard("General care", "scissors", $store.reminders.generalCareOn)
                toggleCard("Recovery check-ins", "cross.case.fill", $store.reminders.recoveryCheckInsOn)
                toggleCard("Weather alerts", "cloud.sun.fill", $store.reminders.weatherAlertsOn)
            }
            .padding(.bottom, 28)
        }
        .plantPotStageScreen()
        .sproutHideNavBar()
        .sproutInteractivePop()
        .onAppear { syncPickers() }
        .onChange(of: store.reminders) { _, _ in
            Task { await store.applyReminders() }
        }
        .onChange(of: morning) { _, newValue in
            let components = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            store.reminders.hour = components.hour ?? 9
            store.reminders.minute = components.minute ?? 0
        }
        .onChange(of: evening) { _, newValue in
            let components = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            store.reminders.eveningHour = components.hour ?? 18
            store.reminders.eveningMinute = components.minute ?? 0
        }
    }

    private var timeCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Reminder time")
                .font(PlantPotChrome.heading(16))
                .foregroundColor(PlantPotChrome.ink)
            HStack {
                Label("Morning", systemImage: "sunrise")
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(PlantPotChrome.muted)
                Spacer()
                DatePicker("", selection: $morning, displayedComponents: .hourAndMinute)
                    .labelsHidden()
            }
            HStack {
                Label("Evening", systemImage: "sunset")
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(PlantPotChrome.muted)
                Spacer()
                DatePicker("", selection: $evening, displayedComponents: .hourAndMinute)
                    .labelsHidden()
            }
        }
        .padding(14)
        .background(cardFill)
        .overlay(cardStroke)
        .padding(.horizontal, SproutTheme.Space.screen)
    }

    private func toggleCard(_ title: String, _ symbol: String, _ isOn: Binding<Bool>) -> some View {
        HStack {
            Image(systemName: symbol)
                .foregroundColor(PlantPotChrome.forest)
                .frame(width: 24)
            Text(title)
                .font(PlantPotChrome.heading(16))
                .foregroundColor(PlantPotChrome.ink)
            Spacer()
            Toggle("", isOn: Binding(
                get: { isOn.wrappedValue },
                set: { value in
                    withAnimation(.easeInOut(duration: 0.25)) {
                        isOn.wrappedValue = value
                    }
                }
            ))
            .labelsHidden()
            .tint(PlantPotChrome.forest)
        }
        .padding(14)
        .background(cardFill)
        .overlay(cardStroke)
        .padding(.horizontal, SproutTheme.Space.screen)
    }

    private var cardFill: some View {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
            .fill(PlantPotChrome.card.opacity(0.96))
    }

    private var cardStroke: some View {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
            .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
    }

    private func syncPickers() {
        morning = date(hour: store.reminders.hour, minute: store.reminders.minute)
        evening = date(hour: store.reminders.eveningHour, minute: store.reminders.eveningMinute)
        Task { await store.notificationService.requestAuthorization() }
    }

    private func date(hour: Int, minute: Int) -> Date {
        var components = DateComponents()
        components.hour = hour
        components.minute = minute
        return Calendar.current.date(from: components) ?? Date()
    }
}

#Preview {
    CareRemindersView(store: .preview)
        .environmentObject(GardenStore())
}
