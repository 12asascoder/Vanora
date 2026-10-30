import Foundation

protocol TaskServing: AnyObject {
    func generate(body: TaskGenerateBody, token: String?) async throws -> TodayTasks
    func today(token: String?) async throws -> TodayTasks
    func complete(taskId: String, token: String?) async throws -> TodayTasks
    func snooze(taskId: String, days: Int, token: String?) async throws -> TodayTasks
    func movePlant(plantId: String, spaceId: String, token: String?) async throws -> TodayTasks
    func setLight(spaceId: String, light: String, sun: Bool, token: String?) async throws -> TodayTasks
}

final class TaskService: TaskServing {
    private let client: SproutHTTPClient
    private let baseURL: URL
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    init(baseURL: URL = SproutConfig.apiBaseURL, client: SproutHTTPClient = .shared) {
        self.client = client
        self.baseURL = baseURL
        decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .iso8601
        encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        encoder.dateEncodingStrategy = .iso8601
    }

    func generate(body: TaskGenerateBody, token: String?) async throws -> TodayTasks {
        let payload: GenerateTasksResponse = try await postJSON(
            path: "/tasks/generate",
            body: body,
            token: token
        )
        return payload.today
    }

    func today(token: String?) async throws -> TodayTasks {
        try await get(path: "/tasks/today", query: ["user_id": CareUser.id], token: token)
    }

    func complete(taskId: String, token: String?) async throws -> TodayTasks {
        try await postJSON(
            path: "/tasks/\(taskId)/complete",
            body: EmptyBody(),
            token: token,
            query: ["user_id": CareUser.id]
        )
    }

    func snooze(taskId: String, days: Int, token: String?) async throws -> TodayTasks {
        try await postJSON(
            path: "/tasks/\(taskId)/snooze",
            body: TaskSnoozeBody(days: days),
            token: token,
            query: ["user_id": CareUser.id]
        )
    }

    func movePlant(plantId: String, spaceId: String, token: String?) async throws -> TodayTasks {
        try await postJSON(
            path: "/plants/\(plantId)/move",
            body: TaskMoveBody(spaceId: spaceId),
            token: token,
            query: ["user_id": CareUser.id]
        )
    }

    func setLight(spaceId: String, light: String, sun: Bool, token: String?) async throws -> TodayTasks {
        try await postJSON(
            path: "/spaces/\(spaceId)/light",
            body: TaskLightBody(lightLevel: light, hasDirectSun: sun),
            token: token,
            query: ["user_id": CareUser.id]
        )
    }

    private struct EmptyBody: Encodable {}

    private func get<T: Decodable>(
        path: String,
        query: [String: String],
        token: String?
    ) async throws -> T {
        var request = URLRequest(url: url(path, query: query))
        request.httpMethod = "GET"
        applyHeaders(to: &request, token: token)
        return try await send(request, retry: true)
    }

    private func postJSON<T: Decodable, Body: Encodable>(
        path: String,
        body: Body,
        token: String?,
        query: [String: String] = [:]
    ) async throws -> T {
        var request = URLRequest(url: url(path, query: query))
        request.httpMethod = "POST"
        applyHeaders(to: &request, token: token)
        request.httpBody = try encoder.encode(body)
        return try await send(request, retry: false)
    }

    private func url(_ path: String, query: [String: String]) -> URL {
        var parts = URLComponents(url: baseURL.appending(path: path), resolvingAgainstBaseURL: false)
        if query.isEmpty == false {
            parts?.queryItems = query.map { URLQueryItem(name: $0.key, value: $0.value) }
        }
        return parts?.url ?? baseURL
    }

    private func applyHeaders(to request: inout URLRequest, token: String?) {
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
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
}
