import SwiftUI

/// Stands in for a plant photo when no verified photograph of that species is bundled yet.
/// It shows the plant's initials on a plain tile, so a missing photo is clear rather than
/// being covered up by an illustration or another plant's photo.
struct PlantPhotoPlaceholder: View {
    let name: String
    /// Point size of the initials.
    var fontSize: CGFloat = 20

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [GardenPalette.thumbTop, GardenPalette.thumbBottom],
                startPoint: .top,
                endPoint: .bottom
            )
            Text(Self.initials(of: name))
                .font(.system(size: fontSize, weight: .semibold, design: .rounded))
                .foregroundStyle(GardenPalette.inkSecondary)
        }
        .accessibilityLabel("No photo yet for \(name)")
    }

    /// First letters of the first two words, ignoring a trailing "dwarf": "Aloe vera" → "AV".
    static func initials(of name: String) -> String {
        let words = name.split(whereSeparator: { !$0.isLetter })
            .filter { $0.lowercased() != "dwarf" }
        let letters = words.prefix(2).compactMap(\.first)
        return letters.isEmpty ? "?" : String(letters).uppercased()
    }
}

#Preview("Photo placeholder") {
    HStack(spacing: 12) {
        PlantPhotoPlaceholder(name: "Tradescantia nanouk")
            .frame(width: 60, height: 60)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        PlantPhotoPlaceholder(name: "Aloe vera dwarf", fontSize: 44)
            .frame(width: 140, height: 180)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
    .padding()
}
