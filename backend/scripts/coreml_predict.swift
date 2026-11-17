// Prints the Core ML model's raw scores for each image path given: path<TAB>label=score;label=score...
// Used by compare_models.py (coremltools can't run predictions on this Python version).
import AppKit
import CoreML
import Vision

let modelURL = try MLModel.compileModel(at: URL(fileURLWithPath: CommandLine.arguments[1]))
let model = try VNCoreMLModel(for: MLModel(contentsOf: modelURL))
for path in CommandLine.arguments.dropFirst(2) {
    guard let image = NSImage(contentsOfFile: path)?.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        continue
    }
    let request = VNCoreMLRequest(model: model)
    request.imageCropAndScaleOption = .centerCrop
    try VNImageRequestHandler(cgImage: image).perform([request])
    let scores = (request.results as? [VNClassificationObservation] ?? [])
        .map { "\($0.identifier)=\($0.confidence)" }
    print(path + "\t" + scores.joined(separator: ";"))
}
