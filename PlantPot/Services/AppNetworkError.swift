import CoreLocation
import Foundation

enum AppNetworkError: Error, Equatable, Sendable {
    case offline
    case timeout
    case server
    case unauthorized
    case decoding
    case locationDenied
    case cancelled
    case unknown

    var userMessage: String {
        switch self {
        case .offline:
            return "You are offline. Retry when you are back on Wi-Fi."
        case .timeout:
            return "The server is taking too long. Try again."
        case .server:
            return "The server had a problem. Try again."
        case .unauthorized:
            return "Please sign in again."
        case .decoding:
            return "We could not read the response. Try again."
        case .locationDenied:
            return "Location is off. Enter a place manually."
        case .cancelled:
            return ""
        case .unknown:
            return "Something went wrong. Try again."
        }
    }
}

enum AppErrorMapper {
    nonisolated static func map(_ error: Error, isOnline: Bool) -> AppNetworkError? {
        if isCancellation(error) {
            return nil
        }
        if let app = error as? AppNetworkError {
            return mapApp(app, isOnline: isOnline)
        }
        if let urlError = error as? URLError {
            return mapURLError(urlError, isOnline: isOnline)
        }
        if error is DecodingError {
            return .decoding
        }
        if let locationError = error as? CLError, locationError.code == .denied {
            return .locationDenied
        }
        let nsError = error as NSError
        if nsError.domain == NSURLErrorDomain {
            let code = URLError.Code(rawValue: nsError.code)
            return mapURLError(URLError(code), isOnline: isOnline)
        }
        return .unknown
    }

    nonisolated static func isCancellation(_ error: Error) -> Bool {
        if error is CancellationError {
            return true
        }
        if let app = error as? AppNetworkError, app == .cancelled {
            return true
        }
        if let urlError = error as? URLError, urlError.code == .cancelled {
            return true
        }
        let nsError = error as NSError
        return nsError.domain == NSURLErrorDomain && nsError.code == NSURLErrorCancelled
    }

    private nonisolated static func mapApp(_ error: AppNetworkError, isOnline: Bool) -> AppNetworkError? {
        if error == .cancelled {
            return nil
        }
        if error == .offline && isOnline {
            return .unknown
        }
        return error
    }

    private nonisolated static func mapURLError(_ error: URLError, isOnline: Bool) -> AppNetworkError? {
        switch error.code {
        case .cancelled:
            return nil
        case .notConnectedToInternet, .networkConnectionLost:
            return isOnline ? .unknown : .offline
        case .timedOut:
            return .timeout
        case .userAuthenticationRequired, .userCancelledAuthentication:
            return .unauthorized
        case .cannotParseResponse, .cannotDecodeContentData, .cannotDecodeRawData:
            return .decoding
        default:
            return .unknown
        }
    }
}
