import Foundation

enum PresentationErrorMessage {
    static func isCancellation(_ error: Error) -> Bool {
        if error is CancellationError { return true }
        guard let networkError = error as? NetworkError else { return false }
        return networkError == .cancelled
    }

    static func message(for error: Error) -> String {
        guard let networkError = error as? NetworkError else {
            return "Something went wrong. Please try again."
        }

        switch networkError {
        case .unauthorized:
            return "Your TMDB token is not authorized."
        case .notFound:
            return "The requested content was not found."
        case .rateLimited:
            return "Too many requests. Please try again later."
        case .serverError:
            return "The server is unavailable. Please try again later."
        case .notConnected:
            return "No internet connection. Check your connection and try again."
        case .decodingFailed, .invalidResponse:
            return "The server returned an unexpected response."
        case .cancelled, .invalidURL, .transport, .httpStatus:
            return "Something went wrong. Please try again."
        }
    }
}
