import CoreML
import Vision

struct ScanHint {
    var title: String
    var confidence: Double
}

struct OnDeviceDetector {
    private let request: VNCoreMLRequest?

    init() {
        request = Self.makeRequest()
    }

    func hint(in buffer: CVPixelBuffer) -> ScanHint? {
        guard let request else {
            return nil
        }
        let handler = VNImageRequestHandler(cvPixelBuffer: buffer, orientation: .right)
        try? handler.perform([request])
        guard let best = request.results?.compactMap({ $0 as? VNClassificationObservation }).first else {
            return nil
        }
        guard Double(best.confidence) >= Theme.confidenceThreshold else {
            return nil
        }
        return ScanHint(title: best.identifier, confidence: Double(best.confidence))
    }

    private static func makeRequest() -> VNCoreMLRequest? {
        guard
            let url = Bundle.main.url(forResource: "PlantDetector", withExtension: "mlmodelc"),
            let model = try? MLModel(contentsOf: url),
            let visionModel = try? VNCoreMLModel(for: model)
        else {
            return nil
        }
        let visionRequest = VNCoreMLRequest(model: visionModel)
        visionRequest.imageCropAndScaleOption = .centerCrop
        return visionRequest
    }
}
