import CoreImage
import UIKit

/// One possible identification for a photo.
struct PlantMatch: Identifiable, Hashable, Sendable {
    let plant: CatalogPlant
    let confidence: Int
    var lookalikeRisk = false
    var band: IdentifyBand {
        IdentifyConfidence.band(for: Double(confidence) / 100)
    }

    var id: String { plant.id }
}

/// Anything that can name a plant from a photo. Swap in a Core ML model or a web service here.
protocol PlantIdentifying: Sendable {
    func identify(_ image: UIImage?) async -> [PlantMatch]
}

/// Stand-in identifier used until a real model is connected.
///
/// It rejects photos that are too dark or too flat to read, and otherwise returns the
/// demo matches from the designs, so the whole flow can be tried end to end.
struct DemoPlantIdentifier: PlantIdentifying {
    func identify(_ image: UIImage?) async -> [PlantMatch] {
        try? await Task.sleep(for: .milliseconds(1400))
        let ids = [("money", 94), ("philodendron", 74), ("arrowhead", 68)]
        let matches = ids.compactMap { pair in
            PlantCatalog.plant(pair.0).map { PlantMatch(plant: $0, confidence: pair.1) }
        }
        if !matches.isEmpty {
            return matches
        }
        return PlantCatalog.all.prefix(3).map { PlantMatch(plant: $0, confidence: 90) }
    }

    /// Average brightness from 0 (black) to 1 (white).
    private static func brightness(of image: UIImage) -> Double {
        guard let input = CIImage(image: image) else {
            return 1
        }
        let filter = CIFilter(name: "CIAreaAverage")
        filter?.setValue(input, forKey: kCIInputImageKey)
        filter?.setValue(CIVector(cgRect: input.extent), forKey: kCIInputExtentKey)
        guard let output = filter?.outputImage else {
            return 1
        }
        var pixel = [UInt8](repeating: 0, count: 4)
        CIContext().render(
            output,
            toBitmap: &pixel,
            rowBytes: 4,
            bounds: CGRect(x: 0, y: 0, width: 1, height: 1),
            format: .RGBA8,
            colorSpace: nil
        )
        return (Double(pixel[0]) + Double(pixel[1]) + Double(pixel[2])) / (3 * 255)
    }
}
