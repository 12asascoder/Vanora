import CoreGraphics
import UIKit

/// Reads colour patterns in a leaf photo and turns them into symptom chips, so problems the
/// disease model was never trained on (powder, yellowing, spotting) still reach the suggestions.
/// ponytail: colour shares only, no learned model; swap for a trained problem-group model later.
nonisolated enum PhotoSymptomAnalyzer {
    struct Shares: Equatable {
        var green = 0.0
        var yellow = 0.0
        var brown = 0.0
        var white = 0.0
    }

    private static let side = 64
    /// Share of the pixels that must look like leaf (or leaf damage) before the colours mean anything.
    private static let minLeafShare = 0.3

    static func hints(for image: UIImage) -> Set<String> {
        guard let pixels = rgbaPixels(of: image) else { return [] }
        return hints(from: shares(ofRGBA: pixels))
    }

    static func hints(from shares: Shares) -> Set<String> {
        let leaf = shares.green + shares.yellow + shares.brown + shares.white
        guard leaf >= minLeafShare, shares.green >= 0.1 || shares.yellow >= 0.2 else { return [] }
        var found: Set<String> = []
        if shares.yellow / leaf >= 0.2 {
            found.insert("Yellow leaves")
        }
        if shares.brown / leaf >= 0.05 {
            found.insert("Brown spots")
        }
        if shares.white / leaf >= 0.1, shares.green / leaf >= 0.3 {
            found.insert("White powder")
        }
        return found
    }

    /// Colour shares (0...1 of all pixels) over the centre of a square RGBA bitmap.
    static func shares(ofRGBA pixels: [UInt8]) -> Shares {
        var counts = [0, 0, 0, 0]
        var total = 0
        let firstIndex = side * 15 / 100
        let endIndex = side - firstIndex
        for row in firstIndex..<endIndex {
            for col in firstIndex..<endIndex {
                let base = (row * side + col) * 4
                total += 1
                if let index = bucket(red: pixels[base], green: pixels[base + 1], blue: pixels[base + 2]) {
                    counts[index] += 1
                }
            }
        }
        let count = Double(max(total, 1))
        return Shares(
            green: Double(counts[0]) / count,
            yellow: Double(counts[1]) / count,
            brown: Double(counts[2]) / count,
            white: Double(counts[3]) / count
        )
    }

    /// 0 green, 1 yellow, 2 brown, 3 white, nil for anything else (background, shadow).
    private static func bucket(red: UInt8, green: UInt8, blue: UInt8) -> Int? {
        let rVal = Double(red) / 255
        let gVal = Double(green) / 255
        let bVal = Double(blue) / 255
        let top = max(rVal, gVal, bVal)
        let delta = top - min(rVal, gVal, bVal)
        let sat = top == 0 ? 0 : delta / top
        if sat <= 0.12 {
            return top >= 0.85 ? 3 : nil
        }
        var hue: Double
        if top == rVal {
            hue = 60 * ((gVal - bVal) / delta).truncatingRemainder(dividingBy: 6)
        } else if top == gVal {
            hue = 60 * ((bVal - rVal) / delta + 2)
        } else {
            hue = 60 * ((rVal - gVal) / delta + 4)
        }
        if hue < 0 { hue += 360 }
        if hue >= 70, hue <= 170, sat >= 0.25, top >= 0.15 { return 0 }
        if hue >= 42, hue < 70, sat >= 0.45, top >= 0.55 { return 1 }
        if hue >= 10, hue < 42, sat >= 0.3, top >= 0.15, top <= 0.7 { return 2 }
        return nil
    }

    private static func rgbaPixels(of image: UIImage) -> [UInt8]? {
        guard let cgImage = image.cgImage else { return nil }
        var pixels = [UInt8](repeating: 0, count: side * side * 4)
        let drawn = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(
                data: buffer.baseAddress,
                width: side,
                height: side,
                bitsPerComponent: 8,
                bytesPerRow: side * 4,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return false }
            context.interpolationQuality = .medium
            context.draw(cgImage, in: CGRect(x: 0, y: 0, width: side, height: side))
            return true
        }
        return drawn ? pixels : nil
    }
}
