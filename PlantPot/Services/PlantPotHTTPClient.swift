import Foundation
import os

final class PlantPotHTTPClient {
    static let shared = PlantPotHTTPClient()

    let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    init(session: URLSession = PlantPotHTTPClient.makeSession()) {
        self.session = session
        decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .iso8601
        encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        encoder.dateEncodingStrategy = .iso8601
    }

    static func makeSession() -> URLSession {
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = PlantPotConfig.requestTimeoutSeconds
        config.timeoutIntervalForResource = PlantPotConfig.resourceTimeoutSeconds
        config.waitsForConnectivity = false
        return URLSession(configuration: config)
    }

    func getJSON<T: Decodable>(url: URL, token: String? = nil) async throws -> T {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        applyHeaders(to: &request, token: token, json: true)
        return try await send(request, retry: true)
    }

    func postJSON<T: Decodable, Body: Encodable>(
        url: URL,
        body: Body,
        token: String? = nil
    ) async throws -> T {
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        applyHeaders(to: &request, token: token, json: true)
        request.httpBody = try encoder.encode(body)
        return try await send(request, retry: false)
    }

    func data(for request: URLRequest, retry: Bool) async throws -> (Data, HTTPURLResponse) {
        let attempts = retry ? PlantPotConfig.retryCount : 0
        var lastError: AppNetworkError = .unknown
        for attempt in 0...attempts {
            do {
                return try await once(request)
            } catch let error as AppNetworkError {
                lastError = error
                if retry, shouldRetry(error), attempt < attempts {
                    try await Task.sleep(for: backoff(attempt))
                    continue
                }
                throw error
            }
        }
        throw lastError
    }

    private func once(_ request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        let started = Date()
        do {
            let (data, response) = try await session.data(for: request)
            let status = (response as? HTTPURLResponse)?.statusCode ?? -1
            log(request, status: status, started: started, error: nil)
            guard let http = response as? HTTPURLResponse else {
                throw AppNetworkError.unknown
            }
            if let mapped = mapStatus(http.statusCode) {
                throw mapped
            }
            return (data, http)
        } catch let error as AppNetworkError {
            throw error
        } catch {
            log(request, status: -1, started: started, error: error)
            if AppErrorMapper.isCancellation(error) {
                throw AppNetworkError.cancelled
            }
            throw AppErrorMapper.map(error, isOnline: NetworkMonitor.shared.isOnline) ?? .unknown
        }
    }

    func wakeBackend() async {
        var request = URLRequest(url: PlantPotConfig.apiBaseURL.appending(path: "/health"))
        request.httpMethod = "GET"
        request.timeoutInterval = PlantPotConfig.healthTimeoutSeconds
        do {
            _ = try await data(for: request, retry: true)
            PlantPotLog.network.info("backend health wake ok")
        } catch {
            let mapped = AppErrorMapper.map(error, isOnline: NetworkMonitor.shared.isOnline)
            PlantPotLog.network.error(
                "backend health wake failed mapped=\(String(describing: mapped), privacy: .public)"
            )
        }
    }

    private func send<T: Decodable>(_ request: URLRequest, retry: Bool) async throws -> T {
        let (data, _) = try await data(for: request, retry: retry)
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            PlantPotLog.network.error("decode failed url=\(request.url?.absoluteString ?? "", privacy: .public)")
            throw AppNetworkError.decoding
        }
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

    private func mapStatus(_ status: Int) -> AppNetworkError? {
        if status == 401 || status == 403 {
            return .unauthorized
        }
        if status == 408 {
            return .timeout
        }
        if status >= 500 {
            return .server
        }
        if status >= 400 {
            return .server
        }
        return nil
    }

    private func shouldRetry(_ error: AppNetworkError) -> Bool {
        error == .timeout || error == .server
    }

    private func backoff(_ attempt: Int) -> Duration {
        .milliseconds(400 * Int(pow(2.0, Double(attempt))))
    }

    private func log(_ request: URLRequest, status: Int, started: Date, error: Error?) {
        let duration = Date().timeIntervalSince(started)
        let method = request.httpMethod ?? "GET"
        let url = request.url?.absoluteString ?? ""
        let mapped = error.flatMap { AppErrorMapper.map($0, isOnline: NetworkMonitor.shared.isOnline) }
        let mappedText = String(describing: mapped)
        PlantPotLog.network.info(
            "\(method, privacy: .public) \(url, privacy: .public) status=\(status)"
        )
        PlantPotLog.network.info(
            "duration=\(duration, format: .fixed(precision: 3)) mapped=\(mappedText, privacy: .public)"
        )
    }
}
