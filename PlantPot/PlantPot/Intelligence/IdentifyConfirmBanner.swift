import SwiftUI

/// Thin confirmation / abstain banner for add-plant identification results.
struct IdentifyConfirmBanner: View {
    let matches: [PlantMatch]

    private var top: PlantMatch? { matches.first }
    private var message: String {
        guard let top else {
            return IdentifyConfidence.userMessage(band: .low, lookalike: false)
        }
        return IdentifyConfidence.userMessage(band: top.band, lookalike: top.lookalikeRisk)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(message)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(GardenPalette.ink)
            if let top {
                Text("Top match confidence \(top.confidence)%")
                    .font(.system(size: 12))
                    .foregroundStyle(GardenPalette.inkSecondary)
                if IdentifyConfidence.shouldAbstain(Double(top.confidence) / 100) {
                    Text("We won’t auto-assign this plant.")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(GardenPalette.careInk)
                }
            }
            Text("Photos may be sent to Pl@ntNet when online. Location EXIF is stripped unless you opt in.")
                .font(.system(size: 11))
                .foregroundStyle(GardenPalette.inkTertiary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(GardenPalette.sageSoft.opacity(0.55)))
    }
}

#Preview {
    IdentifyConfirmBanner(matches: [])
        .padding()
}
