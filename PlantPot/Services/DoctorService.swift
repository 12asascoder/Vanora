import Foundation

final class DoctorService {
    private let client: PlantPotHTTPClient
    private let baseURL: URL
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    init(baseURL: URL = PlantPotConfig.apiBaseURL, client: PlantPotHTTPClient = .shared) {
        self.client = client
        self.baseURL = baseURL
        decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .iso8601
        encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        encoder.dateEncodingStrategy = .iso8601
    }

    func identifySpecies(image: Data, token: String?) async throws -> IdentifyResponse {
        try await postMultipart(
            path: "/v1/plants/identify",
            image: image,
            fields: [:],
            token: token,
            timeout: PlantPotConstants.identifyTimeoutSeconds
        )
    }

    func detect(image: Data, token: String?) async throws -> DetectResponse {
        try await postMultipart(
            path: "/v1/doctor/detect",
            image: image,
            fields: [:],
            token: token
        )
    }

    func diagnose(image: Data, notes: String, plantId: String?, token: String?) async throws -> DiagnoseResponse {
        var fields = ["notes": notes]
        if let plantId {
            fields["plant_id"] = plantId
        }
        return try await postMultipart(
            path: "/v1/doctor/diagnose",
            image: image,
            fields: fields,
            token: token,
            timeout: PlantPotConstants.diagnoseTimeoutSeconds
        )
    }

    func createRecovery(diagnosisId: String, token: String?) async throws -> RecoveryPlan {
        struct Body: Encodable { var diagnosisId: String }
        return try await postJSON(path: "/v1/doctor/recovery", body: Body(diagnosisId: diagnosisId), token: token)
    }

    func recovery(id: String, token: String?) async throws -> RecoveryPlan {
        try await get(path: "/v1/doctor/recovery/\(id)", token: token)
    }

    func completeTask(planId: String, taskId: String, token: String?) async throws -> RecoveryPlan {
        try await postJSON(
            path: "/v1/doctor/recovery/\(planId)/tasks/\(taskId)/complete",
            body: EmptyBody(),
            token: token
        )
    }

    func checkin(planId: String, image: Data, notes: String, token: String?) async throws -> RecoveryPlan {
        try await postMultipart(
            path: "/v1/doctor/recovery/\(planId)/checkin",
            image: image,
            fields: ["notes": notes],
            token: token
        )
    }

    func history(token: String?) async throws -> [HistoryItem] {
        try await get(path: "/v1/doctor/history", token: token)
    }

    func health() async throws -> Bool {
        var request = URLRequest(url: baseURL.appending(path: "/health"))
        request.httpMethod = "GET"
        request.timeoutInterval = PlantPotConfig.healthTimeoutSeconds
        let (_, response) = try await client.data(for: request, retry: true)
        return response.statusCode == 200
    }

    private struct EmptyBody: Encodable {}

    private func get<T: Decodable>(path: String, token: String?) async throws -> T {
        var request = URLRequest(url: baseURL.appending(path: path))
        request.httpMethod = "GET"
        applyHeaders(to: &request, token: token, json: true)
        return try await send(request, retry: true)
    }

    private func postJSON<T: Decodable, Body: Encodable>(
        path: String,
        body: Body,
        token: String?
    ) async throws -> T {
        var request = URLRequest(url: baseURL.appending(path: path))
        request.httpMethod = "POST"
        applyHeaders(to: &request, token: token, json: true)
        request.httpBody = try encoder.encode(body)
        return try await send(request, retry: false)
    }

    private func postMultipart<T: Decodable>(
        path: String,
        image: Data,
        fields: [String: String],
        token: String?,
        timeout: TimeInterval? = nil
    ) async throws -> T {
        let boundary = "plantpot-\(UUID().uuidString)"
        var request = URLRequest(url: baseURL.appending(path: path))
        request.httpMethod = "POST"
        applyHeaders(to: &request, token: token, json: false)
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        request.httpBody = Self.multipartBody(boundary: boundary, image: image, fields: fields)
        if let timeout {
            request.timeoutInterval = timeout
        }
        return try await send(request, retry: false)
    }

    private func applyHeaders(to request: inout URLRequest, token: String?, json: Bool) {
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if json {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        if let token, token.isEmpty == false {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
    }

    private func send<T: Decodable>(_ request: URLRequest, retry: Bool) async throws -> T {
        let (data, _) = try await client.data(for: request, retry: retry)
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw AppNetworkError.decoding
        }
    }

    private static func multipartBody(boundary: String, image: Data, fields: [String: String]) -> Data {
        var body = Data()
        let lineBreak = "\r\n"
        for (key, value) in fields {
            body.append("--\(boundary)\(lineBreak)")
            body.append("Content-Disposition: form-data; name=\"\(key)\"\(lineBreak)\(lineBreak)")
            body.append("\(value)\(lineBreak)")
        }
        body.append("--\(boundary)\(lineBreak)")
        body.append("Content-Disposition: form-data; name=\"image\"; filename=\"plant.jpg\"\(lineBreak)")
        body.append("Content-Type: image/jpeg\(lineBreak)\(lineBreak)")
        body.append(image)
        body.append(lineBreak)
        body.append("--\(boundary)--\(lineBreak)")
        return body
    }
}

private extension Data {
    mutating func append(_ string: String) {
        if let data = string.data(using: .utf8) {
            append(data)
        }
    }
}
