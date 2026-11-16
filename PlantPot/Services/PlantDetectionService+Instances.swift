import CoreVideo
import UIKit
import Vision

extension PlantDetectionService {
    func identifyPlants(in image: UIImage) -> [DetectedPlant] {
        var detections = detectAll(in: image)
        if detections.isEmpty {
            let fallback = detect(in: image)
            if fallback.isPlant {
                detections = [detectedPlant(from: fallback, image: image)]
            }
        }
        return detections
    }

    func detectAll(in image: UIImage) -> [DetectedPlant] {
        let crops = instanceCrops(from: image)
        let source = crops.isEmpty ? [image] : crops
        return source.compactMap { crop in
            let result = detect(in: crop)
            guard result.isPlant else {
                return nil
            }
            return detectedPlant(from: result, image: crop)
        }
    }

    private func detectedPlant(from result: DetectionResult, image: UIImage) -> DetectedPlant {
        let label = cleaned(result.label)
        let resolved = PlantDetectionLibrary.displayName(from: label) ?? label
        let scientific = PlantDetectionLibrary.scientificName(from: label) ?? ""
        return DetectedPlant(
            image: image,
            label: CareGardenPlantMatcher.isGenericName(resolved) ? "" : resolved,
            scientificName: scientific,
            confidence: result.confidence,
            isPlant: true,
            source: Self.onDeviceSource,
            diseaseLabel: result.diseaseLabel ?? ""
        )
    }

    func jpegForIdentify(from image: UIImage) -> Data? {
        scaled(image, maxSide: 1024).jpegData(compressionQuality: 0.7)
    }

    func enrich(_ detections: [DetectedPlant], hits: [IdentifyHit]) -> [DetectedPlant] {
        guard hits.isEmpty == false else {
            return detections
        }
        if detections.count == 1, let first = detections.first, let hit = hits.first {
            return [merged(first, hit: hit)]
        }
        return detections.map { detection in
            let match = hits.first { hit in
                namesOverlap(detection.label, hit.commonName)
            } ?? hits.first
            guard let match else {
                return detection
            }
            return merged(detection, hit: match)
        }
    }

    private func merged(_ detection: DetectedPlant, hit: IdentifyHit) -> DetectedPlant {
        var copy = detection
        let resolved = CareGardenPlantMatcher.visibleGardenName(common: hit.commonName)
        guard CareGardenPlantMatcher.isGenericName(resolved) == false else {
            return copy
        }
        copy.label = resolved
        copy.scientificName = ""
        copy.confidence = max(detection.confidence, Float(hit.confidence))
        copy.source = hit.source
        return copy
    }

    private func instanceCrops(from image: UIImage) -> [UIImage] {
        let working = scaled(image, maxSide: 720)
        guard let cgImage = working.cgImage else {
            return []
        }
        let request = VNGenerateForegroundInstanceMaskRequest()
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        do {
            try handler.perform([request])
        } catch {
            return []
        }
        guard let observation = request.results?.first else {
            return []
        }
        var crops: [UIImage] = []
        for index in observation.allInstances {
            guard let buffer = try? observation.generateMaskedImage(
                ofInstances: IndexSet(integer: index),
                from: handler,
                croppedToInstancesExtent: true
            ) else {
                continue
            }
            if let crop = UIImage(pixelBuffer: buffer), isUsefulCrop(crop, parent: working) {
                crops.append(crop)
            }
        }
        if crops.count <= 1 {
            return []
        }
        return crops
    }

    private func isUsefulCrop(_ crop: UIImage, parent: UIImage) -> Bool {
        let area = crop.size.width * crop.size.height
        let parentArea = parent.size.width * parent.size.height
        guard parentArea > 0 else {
            return false
        }
        let ratio = area / parentArea
        return ratio >= 0.08 && ratio <= 0.95
    }

    private func scaled(_ image: UIImage, maxSide: CGFloat) -> UIImage {
        let longest = max(image.size.width, image.size.height)
        guard longest > maxSide, longest > 0 else {
            return image
        }
        let scale = maxSide / longest
        let size = CGSize(
            width: (image.size.width * scale).rounded(),
            height: (image.size.height * scale).rounded()
        )
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
    }

    private func cleaned(_ label: String) -> String {
        label.replacingOccurrences(of: "_", with: " ").localizedCapitalized
    }

    private func namesOverlap(_ lhs: String, _ rhs: String) -> Bool {
        let left = lhs.lowercased()
        let right = rhs.lowercased()
        guard left.isEmpty == false, right.isEmpty == false else {
            return false
        }
        return left == right || left.contains(right) || right.contains(left)
    }
}

private extension UIImage {
    convenience init?(pixelBuffer: CVPixelBuffer) {
        let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
        let context = CIContext()
        guard let cgImage = context.createCGImage(ciImage, from: ciImage.extent) else {
            return nil
        }
        self.init(cgImage: cgImage)
    }
}
