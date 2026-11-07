import MapKit
import SwiftUI

struct ManualLocationSheet: View {
    var title: String = "Add location manually"
    var onPick: (PlaceSnapshot) -> Void
    var onClose: () -> Void

    @State private var query = ""
    @State private var search = PlaceSearchService()
    @State private var isResolving = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: SproutTheme.Space.medium) {
                TextField("City, neighbourhood, or pin code", text: $query)
                    .font(GardenType.roundedBody(15))
                    .foregroundColor(Palette.ink)
                    .padding(14)
                    .background(Palette.cream)
                    .clipShape(RoundedRectangle(cornerRadius: SproutTheme.Radius.search, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: SproutTheme.Radius.search, style: .continuous)
                            .stroke(Palette.woodLight.opacity(0.7), lineWidth: 0.8)
                    )
                    .onChange(of: query) { _, value in
                        search.update(value)
                    }
                if let errorMessage {
                    Text(errorMessage)
                        .font(GardenType.roundedCaption(12))
                        .foregroundColor(Palette.terracotta)
                }
                if search.results.isEmpty && query.trimmingCharacters(in: .whitespaces).isEmpty == false {
                    Text("No matching places yet. Try a city name.")
                        .font(GardenType.roundedCaption(12))
                        .foregroundColor(Palette.ink.opacity(0.65))
                }
                List(search.results, id: \.self) { item in
                    Button {
                        Task { await pick(item) }
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.title)
                                .font(GardenType.serifHeading(15))
                                .foregroundColor(Palette.ink)
                            if item.subtitle.isEmpty == false {
                                Text(item.subtitle)
                                    .font(GardenType.roundedCaption(12))
                                    .foregroundColor(Palette.ink.opacity(0.65))
                            }
                        }
                    }
                    .disabled(isResolving)
                    .listRowBackground(Palette.cream.opacity(0.55))
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .padding(.horizontal, SproutTheme.Space.screen)
            .padding(.top, SproutTheme.Space.medium)
            .gardenScreen()
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", action: onClose)
                        .foregroundColor(Palette.terracotta)
                }
            }
            .overlay {
                if isResolving {
                    ProgressView("Saving this place")
                        .tint(Palette.terracotta)
                        .padding()
                        .background(Palette.cream, in: RoundedRectangle(cornerRadius: 16))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Palette.woodLight.opacity(0.7), lineWidth: 0.8)
                        )
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func pick(_ completion: MKLocalSearchCompletion) async {
        isResolving = true
        errorMessage = nil
        do {
            let place = try await search.resolve(completion)
            onPick(place)
        } catch {
            errorMessage = "We could not pin that place. Try another result."
        }
        isResolving = false
    }
}

@Observable
final class PlaceSearchService: NSObject, MKLocalSearchCompleterDelegate {
    var results: [MKLocalSearchCompletion] = []
    private let completer = MKLocalSearchCompleter()

    override init() {
        super.init()
        completer.delegate = self
        completer.resultTypes = .address
    }

    func update(_ query: String) {
        completer.queryFragment = query
    }

    func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        results = Array(completer.results.prefix(12))
    }

    func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) {
        results = []
    }

    func resolve(_ completion: MKLocalSearchCompletion) async throws -> PlaceSnapshot {
        let request = MKLocalSearch.Request(completion: completion)
        let response = try await MKLocalSearch(request: request).start()
        guard let item = response.mapItems.first else {
            throw PlaceSearchError.missingCoordinate
        }
        let location = item.location
        let city = item.addressRepresentations?.cityName
            ?? completion.title
        return PlaceSnapshot(
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude,
            cityName: city,
            region: completion.subtitle,
            country: "",
            countryCode: countryCodeHint(from: completion.subtitle),
            timeZoneIdentifier: TimeZone.current.identifier,
            source: .manual
        )
    }
}

enum PlaceSearchError: Error {
    case missingCoordinate
}

private func countryCodeHint(from subtitle: String) -> String {
    let lower = subtitle.lowercased()
    if lower.contains("india") || lower.contains("tamil nadu") {
        return "IN"
    }
    return ""
}

#Preview {
    ManualLocationSheet(onPick: { _ in }, onClose: {})
}
