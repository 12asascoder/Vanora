import Foundation

protocol DoctorService {
    func recentDiagnoses() async throws -> [DiagnosisSummary]
    func gardenPlants() async throws -> [GardenPlant]
    func diagnose(imageData: Data, notes: String) async throws -> Diagnosis
    func startPlan(for diagnosis: Diagnosis) async throws -> RecoveryTrack
}

enum DoctorServiceError: Error {
    case unavailable
    case notSure
}

struct EmptyDoctorService: DoctorService {
    func recentDiagnoses() async throws -> [DiagnosisSummary] {
        []
    }

    func gardenPlants() async throws -> [GardenPlant] {
        []
    }

    func diagnose(imageData: Data, notes: String) async throws -> Diagnosis {
        throw DoctorServiceError.notSure
    }

    func startPlan(for diagnosis: Diagnosis) async throws -> RecoveryTrack {
        throw DoctorServiceError.unavailable
    }
}

private struct WireStep: Decodable {
    var order: Int
    var title: String
    var detail: String
    var sourceName: String
    var sourceUrl: String
}

private struct WireDiagnosis: Decodable {
    var plantName: String
    var confidence: Double
    var diseaseName: String
    var explanation: String
    var isUnsure: Bool
    var steps: [WireStep]
}

private struct WireTask: Decodable {
    var title: String
    var isDone: Bool
    var sourceName: String
}

private struct WireTrack: Decodable {
    var plantName: String
    var day: Int
    var totalDays: Int
    var doneCount: Int
    var totalTasks: Int
    var tasks: [WireTask]
}

struct LiveDoctorService: DoctorService {
    var session: URLSession = .shared

    func recentDiagnoses() async throws -> [DiagnosisSummary] {
        []
    }

    func gardenPlants() async throws -> [GardenPlant] {
        []
    }

    func diagnose(imageData: Data, notes: String) async throws -> Diagnosis {
        let endpoint = try apiURL("diagnose")
        let request = imageRequest(endpoint)
        let payload = imageBody(imageData, notes)
        let (data, response) = try await session.upload(for: request, from: payload)
        try check(response)
        let wire = try decoder.decode(WireDiagnosis.self, from: data)
        return Diagnosis(
            plantName: wire.plantName,
            confidence: wire.confidence,
            diseaseName: wire.diseaseName,
            explanation: wire.explanation,
            steps: wire.steps.map(step(from:)),
            isUnsure: wire.isUnsure
        )
    }

    func startPlan(for diagnosis: Diagnosis) async throws -> RecoveryTrack {
        let endpoint = try apiURL("recovery")
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: planBody(diagnosis))
        let (data, response) = try await session.data(for: request)
        try check(response)
        let wire = try decoder.decode(WireTrack.self, from: data)
        return RecoveryTrack(
            plantName: wire.plantName,
            day: wire.day,
            totalDays: wire.totalDays,
            doneCount: wire.doneCount,
            totalTasks: wire.totalTasks,
            tasks: wire.tasks.map(task(from:)),
            photos: []
        )
    }
}

private let boundary = "SproutsBoundary"

private var decoder: JSONDecoder {
    let decoder = JSONDecoder()
    decoder.keyDecodingStrategy = .convertFromSnakeCase
    return decoder
}

private func apiURL(_ path: String) throws -> URL {
    guard
        let text = Bundle.main.object(forInfoDictionaryKey: "DOCTOR_API_URL") as? String,
        let url = URL(string: text)
    else {
        throw DoctorServiceError.unavailable
    }
    return url.appendingPathComponent(path)
}

private func check(_ response: URLResponse) throws {
    guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
        throw DoctorServiceError.unavailable
    }
}

private func imageRequest(_ url: URL) -> URLRequest {
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    let header = "multipart/form-data; boundary=\(boundary)"
    request.setValue(header, forHTTPHeaderField: "Content-Type")
    return request
}

private func imageBody(_ imageData: Data, _ notes: String) -> Data {
    var body = Data()
    func add(_ text: String) {
        body.append(Data(text.utf8))
    }
    add("--\(boundary)\r\n")
    add("Content-Disposition: form-data; name=\"notes\"\r\n\r\n")
    add(notes)
    add("\r\n--\(boundary)\r\n")
    add("Content-Disposition: form-data; name=\"image\"; filename=\"plant.jpg\"\r\n")
    add("Content-Type: image/jpeg\r\n\r\n")
    body.append(imageData)
    add("\r\n--\(boundary)--\r\n")
    return body
}

private func step(from wire: WireStep) -> CareStep {
    CareStep(
        id: UUID(),
        order: wire.order,
        title: wire.title,
        detail: wire.detail,
        sourceName: wire.sourceName,
        sourceURL: wire.sourceUrl
    )
}

private func task(from wire: WireTask) -> RecoveryTask {
    RecoveryTask(id: UUID(), title: wire.title, isDone: wire.isDone, sourceName: wire.sourceName)
}

private func planBody(_ diagnosis: Diagnosis) -> [String: Any] {
    let steps = diagnosis.steps.map { step in
        [
            "title": step.title,
            "source_name": step.sourceName,
            "source_url": step.sourceURL
        ]
    }
    return [
        "plant_name": diagnosis.plantName,
        "is_unsure": diagnosis.isUnsure,
        "steps": steps
    ]
}
