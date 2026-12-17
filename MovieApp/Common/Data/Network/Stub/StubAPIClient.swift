#if DEBUG
import Foundation

enum StubAPIClientError: Error, Equatable, LocalizedError {
    case unsupportedEndpoint(Endpoint)

    var errorDescription: String? {
        switch self {
        case let .unsupportedEndpoint(endpoint):
            "StubAPIClient does not support \(endpoint.path)"
        }
    }
}

actor StubAPIClient: APIClient {
    enum Mode: Sendable {
        case online
        case offline
        case successThenFailure
        case failureThenSuccess
    }

    private let mode: Mode
    private var callCount = 0

    init(mode: Mode) {
        self.mode = mode
    }

    func get<T: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> T {
        guard endpoint == TMDBEndpoint.genres.endpoint else {
            throw StubAPIClientError.unsupportedEndpoint(endpoint)
        }

        callCount += 1

        switch mode {
        case .offline:
            throw NetworkError.notConnected
        case .online:
            return try Self.decodeGenres()
        case .successThenFailure:
            if callCount == 1 {
                return try Self.decodeGenres()
            }
            throw NetworkError.serverError
        case .failureThenSuccess:
            if callCount == 1 {
                throw NetworkError.serverError
            }
            return try Self.decodeGenres()
        }
    }

    private static func decodeGenres<T: Decodable & Sendable>() throws -> T {
        do {
            return try JSONDecoder().decode(T.self, from: Data(genresJSON.utf8))
        } catch {
            throw NetworkError.decodingFailed
        }
    }

    private static let genresJSON = """
    {
      "genres": [
        { "id": 28, "name": "Action" },
        { "id": 35, "name": "Comedy" },
        { "id": 18, "name": "Drama" }
      ]
    }
    """
}
#endif
