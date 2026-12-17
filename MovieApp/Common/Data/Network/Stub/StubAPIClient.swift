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
        case movieListFailure
        case movieListFailFirst
    }

    private let mode: Mode
    private var callCount = 0
    private var movieCallCount = 0

    init(mode: Mode) {
        self.mode = mode
    }

    func get<T: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> T {
        guard endpoint.path == TMDBEndpoint.genres.endpoint.path
                || endpoint.path == TMDBEndpoint.discover(genreID: 28, page: 1).endpoint.path else {
            throw StubAPIClientError.unsupportedEndpoint(endpoint)
        }

        let isMovieList = endpoint.path == "/discover/movie"

        switch mode {
        case .offline:
            throw NetworkError.notConnected
        case .movieListFailure:
            if isMovieList { throw NetworkError.serverError }
            return try Self.decode(Self.genresJSON)
        case .movieListFailFirst:
            if isMovieList {
                movieCallCount += 1
                if movieCallCount == 1 { throw NetworkError.serverError }
                return try Self.decode(Self.moviesJSON)
            }
            return try Self.decode(Self.genresJSON)
        case .online, .successThenFailure, .failureThenSuccess:
            callCount += 1
        }

        switch mode {
        case .online:
            return try Self.decode(isMovieList ? Self.moviesJSON : Self.genresJSON)
        case .successThenFailure:
            if callCount == 1 {
                return try Self.decode(Self.genresJSON)
            }
            throw NetworkError.serverError
        case .failureThenSuccess:
            if callCount == 1 {
                throw NetworkError.serverError
            }
            return try Self.decode(Self.genresJSON)
        case .offline, .movieListFailure, .movieListFailFirst:
            throw NetworkError.notConnected
        }
    }

    private static func decode<T: Decodable & Sendable>(_ json: String) throws -> T {
        do {
            return try JSONDecoder.tmdb.decode(T.self, from: Data(json.utf8))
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

    private static let moviesJSON = """
    {
      "page": 1,
      "results": [
        {
          "id": 76341,
          "title": "Mad Max: Fury Road",
          "poster_path": null,
          "release_date": "2015-05-15",
          "vote_average": 7.9,
          "overview": "An apocalyptic story of survival."
        },
        {
          "id": 157336,
          "title": "Interstellar",
          "poster_path": null,
          "release_date": "2014-11-05",
          "vote_average": 8.2,
          "overview": "A team travels beyond the galaxy."
        }
      ],
      "total_pages": 1,
      "total_results": 2
    }
    """
}
#endif
