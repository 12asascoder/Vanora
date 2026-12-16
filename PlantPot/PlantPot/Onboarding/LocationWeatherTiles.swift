import SwiftUI

/// Now, sun and rain for the chosen city, once the weather has loaded.
struct LocationWeatherTiles: View {
    let app: AppModel

    @State private var loadFailed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let weather = app.weather {
                HStack(spacing: 8) {
                    tile("Now", app.temperatureText(weather.temperature))
                    tile("Sun", "\(Int(weather.sunHours.rounded())) h")
                    tile("Rain", weather.rainTomorrow ? "Tomorrow" : "Dry")
                }
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(GardenPalette.surface))
            } else if loadFailed {
                HStack(spacing: 10) {
                    Image(systemName: "wifi.exclamationmark")
                        .foregroundStyle(GardenPalette.inkSecondary)
                    Text("Couldn’t load the weather.")
                        .font(.system(size: 13))
                        .foregroundStyle(GardenPalette.inkSecondary)
                    Button("Try again") {
                        Task { await load() }
                    }
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(GardenPalette.forest)
                }
            } else {
                HStack(spacing: 10) {
                    ProgressView()
                    Text("Loading this week’s weather…")
                        .font(.system(size: 13))
                        .foregroundStyle(GardenPalette.inkSecondary)
                }
            }
            Text("We’ll favour plants that suit your climate.")
                .font(.system(size: 13))
                .foregroundStyle(GardenPalette.inkSecondary)
        }
        .task(id: app.profile.city ?? "") { await load() }
    }

    private func load() async {
        guard app.weather == nil else {
            return
        }
        loadFailed = false
        loadFailed = await app.refreshWeather(force: true) == false
    }

    private func tile(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(GardenPalette.inkSecondary)
            Text(value)
                .font(GardenFont.rounded(19))
                .foregroundStyle(GardenPalette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(GardenPalette.sunken))
    }
}

// MARK: - Previews
#Preview("Sign in") {
    SignInView(app: AppModel(storageURL: nil), navigation: .preview)
}

#Preview("Location") {
    LocationStepView(app: AppModel(storageURL: nil), navigation: .preview)
}
