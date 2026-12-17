import SwiftUI

// MARK: - Header

/// Greeting, weather chip, the add button, the Garden/List switch and the health filters.
struct GardenHeaderView: View {
    let model: MyGardenViewModel
    var weather: WeatherSnapshot?
    var usesCelsius = true
    var isNight = false
    let onAddPlant: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            titleRow
            controlsRow
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 28)
        .background(alignment: .top) {
            LinearGradient(
                gradient: Gradient(stops: [
                    Gradient.Stop(color: headerSky.opacity(0.96), location: 0),
                    Gradient.Stop(color: headerSky.opacity(0.96), location: 0.55),
                    Gradient.Stop(color: headerSky.opacity(0), location: 1)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea(edges: .top)
            .allowsHitTesting(false)
            .animation(GardenAnim.weather, value: weather?.gardenMood)
        }
    }

    private var headerSky: Color {
        if isNight {
            return GardenTimeOfDay.nightSky
        }
        guard let weather else {
            return GardenPalette.skyTop
        }
        return GardenSkyBackdrop.colors(for: weather.gardenMood).top
    }

    private var titleRow: some View {
        HStack(alignment: .center, spacing: 10) {
            Text(model.title)
                .font(GardenFont.rounded(28))
                .foregroundStyle(isNight ? GardenPalette.surface : GardenPalette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
            if let weather {
                GardenWeatherChip(weather: weather, usesCelsius: usesCelsius)
            }
            GardenCircleButton(systemImage: "plus", isFilled: true, label: "Add a plant", action: onAddPlant)
        }
    }

    private var controlsRow: some View {
        HStack(spacing: 6) {
            GardenSegmentedControl(selection: model.viewMode) { mode in
                withAnimation(GardenAnim.snappy) {
                    model.show(mode)
                }
            }
            if model.showsFilters {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 5) {
                        ForEach(model.filterChips) { chip in
                            GardenFilterChipView(chip: chip, isSelected: chip.filter == model.filter) {
                                withAnimation(GardenAnim.snappy) {
                                    model.apply(chip.filter)
                                }
                            }
                        }
                    }
                    .padding(.vertical, 2)
                }
                .transition(.opacity)
            }
        }
    }
}

// MARK: - Circle button

/// Round icon button in the header.
struct GardenCircleButton: View {
    let systemImage: String
    let isFilled: Bool
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 18, weight: isFilled ? .bold : .medium))
                .foregroundStyle(isFilled ? GardenPalette.surface : GardenPalette.ink)
                .frame(width: 44, height: 44)
                .background(Circle().fill(isFilled ? GardenPalette.forest : GardenPalette.surface.opacity(0.94)))
                .overlay(Circle().stroke(isFilled ? Color.clear : GardenPalette.border, lineWidth: 1))
                .shadow(color: GardenPalette.shadow.opacity(isFilled ? 0 : 0.1), radius: 6, y: 4)
        }
        .buttonStyle(GardenPressStyle())
        .accessibilityLabel(label)
    }
}

// MARK: - Garden / List switch

/// Two-option capsule switch. The green thumb slides between options.
struct GardenSegmentedControl: View {
    let selection: GardenViewMode
    let onSelect: (GardenViewMode) -> Void

    @Namespace private var thumb

    var body: some View {
        HStack(spacing: 0) {
            ForEach(GardenViewMode.allCases) { mode in
                let isOn = mode == selection
                Button {
                    onSelect(mode)
                } label: {
                    Text(mode.title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(isOn ? GardenPalette.surface : GardenPalette.inkSecondary)
                        .padding(.horizontal, 12)
                        .frame(height: 34)
                        .background {
                            if isOn {
                                Capsule()
                                    .fill(GardenPalette.forest)
                                    .matchedGeometryEffect(id: "thumb", in: thumb)
                            }
                        }
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .padding(3)
        .background(Capsule().fill(GardenPalette.surface.opacity(0.9)))
        .overlay(Capsule().stroke(GardenPalette.border, lineWidth: 1))
        .shadow(color: GardenPalette.shadow.opacity(0.12), radius: 6, y: 4)
    }
}

// MARK: - Filter chip

/// "All 5" or a health dot with its count.
struct GardenFilterChipView: View {
    let chip: GardenFilterChip
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                if let health = chip.health {
                    Circle()
                        .fill(health.tint)
                        .frame(width: 9, height: 9)
                        .overlay(Circle().stroke(GardenPalette.surface, lineWidth: 1.5))
                }
                Text(chip.title)
                    .font(.system(size: 13, weight: .semibold))
                    .contentTransition(.numericText())
            }
            .foregroundStyle(isSelected ? GardenPalette.surface : GardenPalette.ink)
            .padding(.horizontal, 10)
            .frame(height: 36)
            .background(Capsule().fill(isSelected ? GardenPalette.forest : GardenPalette.surface))
            .overlay(Capsule().stroke(isSelected ? GardenPalette.forest : GardenPalette.borderStrong, lineWidth: 1))
        }
        .buttonStyle(GardenPressStyle())
        .accessibilityLabel(chip.accessibilityLabel)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Weather chip

/// Compact temperature + condition pill shown next to the garden title.
struct GardenWeatherChip: View {
    let weather: WeatherSnapshot
    var usesCelsius = true

    var body: some View {
        let mood = weather.gardenMood
        let tempText = AppModel.formattedTemperature(weather.temperature, usesCelsius: usesCelsius)
        HStack(spacing: 5) {
            Image(systemName: mood.symbolName(isNight: GardenTimeOfDay.isNight()))
                .font(.system(size: 13, weight: .semibold))
            Text(tempText)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .contentTransition(.numericText())
        }
        .foregroundStyle(GardenPalette.ink)
        .padding(.horizontal, 12)
        .frame(height: 36)
        .background(Capsule().fill(GardenPalette.surface.opacity(0.92)))
        .overlay(Capsule().stroke(GardenPalette.border, lineWidth: 1))
        .shadow(color: GardenPalette.shadow.opacity(0.1), radius: 5, y: 3)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(mood.title), \(tempText)")
    }
}

// MARK: - Previews
#Preview("Garden header") {
    GardenHeaderView(
        model: MyGardenViewModel(),
        weather: WeatherSnapshot(
            temperature: 31,
            sunHours: 7,
            rainTomorrow: false,
            stormTonight: false,
            weatherCode: 0
        ),
        onAddPlant: {}
    )
    .background(GardenPalette.skyTop)
}
