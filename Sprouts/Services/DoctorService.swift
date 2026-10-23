import Foundation

protocol DoctorService {
    func recentDiagnoses() async throws -> [DiagnosisSummary]
    func gardenPlants() async throws -> [GardenPlant]
    func diagnose(imageData: Data, notes: String) async throws -> Diagnosis
    func startPlan(for diagnosis: Diagnosis) async throws -> RecoveryTrack
}

enum DoctorServiceError: LocalizedError {
    case unavailable
    case notSure
    case badURL
    case badStatus(Int)
    case decodeFailed

    var errorDescription: String? {
        switch self {
        case .unavailable:
            return "The diagnosis service is unavailable."
        case .notSure:
            return "Not sure yet."
        case .badURL:
            return "DOCTOR_API_URL is missing from the app Info.plist."
        case .badStatus(let code):
            return "Diagnosis server returned HTTP \(code)."
        case .decodeFailed:
            return "The diagnosis response could not be read."
        }
    }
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
    var detail: String?
    var isDone: Bool
    var sourceName: String
    var day: Int?
}

private struct WireTrack: Decodable {
    var plantName: String
    var diseaseName: String?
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
        do {
            let wire = try decoder.decode(WireDiagnosis.self, from: data)
            return Diagnosis(
                plantName: wire.plantName,
                confidence: wire.confidence,
                diseaseName: wire.diseaseName,
                explanation: wire.explanation,
                steps: wire.steps.map(step(from:)),
                isUnsure: wire.isUnsure
            )
        } catch {
            throw DoctorServiceError.decodeFailed
        }
    }

    func startPlan(for diagnosis: Diagnosis) async throws -> RecoveryTrack {
        let endpoint = try apiURL("recovery")
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: planBody(diagnosis))
        let (data, response) = try await session.data(for: request)
        try check(response)
        do {
            let wire = try decoder.decode(WireTrack.self, from: data)
            var track = RecoveryTrack(
                plantName: wire.plantName,
                day: wire.day,
                totalDays: wire.totalDays,
                doneCount: wire.doneCount,
                totalTasks: wire.totalTasks,
                tasks: wire.tasks.map(task(from:)),
                photos: [],
                issue: wire.diseaseName ?? diagnosis.diseaseName
            )
            for index in track.tasks.indices {
                let scheduled = track.tasks[index].day
                track.tasks[index].when = scheduled == track.day ? "Today" : "Day \(scheduled)"
            }
            return track
        } catch {
            throw DoctorServiceError.decodeFailed
        }
    }
}

private let boundary = "SproutsBoundary"

private var decoder: JSONDecoder {
    let decoder = JSONDecoder()
    decoder.keyDecodingStrategy = .convertFromSnakeCase
    return decoder
}

private func apiURL(_ path: String) throws -> URL {
    let text = Bundle.main.object(forInfoDictionaryKey: "DOCTOR_API_URL") as? String
    guard let text, let base = URL(string: text) else {
        throw DoctorServiceError.badURL
    }
    return base.appendingPathComponent(path)
}

private func check(_ response: URLResponse) throws {
    guard let http = response as? HTTPURLResponse else {
        throw DoctorServiceError.unavailable
    }
    guard (200..<300).contains(http.statusCode) else {
        throw DoctorServiceError.badStatus(http.statusCode)
    }
}

private func imageRequest(_ url: URL) -> URLRequest {
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.timeoutInterval = 60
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
    RecoveryTask(
        id: UUID(),
        title: wire.title,
        detail: wire.detail ?? "",
        isDone: wire.isDone,
        sourceName: wire.sourceName,
        day: wire.day ?? 1
    )
}

private func planBody(_ diagnosis: Diagnosis) -> [String: Any] {
    let steps = diagnosis.steps.map { step in
        [
            "title": step.title,
            "detail": step.detail,
            "source_name": step.sourceName,
            "source_url": step.sourceURL
        ]
    }
    return [
        "plant_name": diagnosis.plantName,
        "disease_name": diagnosis.diseaseName,
        "is_unsure": diagnosis.isUnsure,
        "steps": steps
    ]
}
