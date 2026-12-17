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
        case movieDetailFailure
        case reviewListFailure
    }

    private let mode: Mode
    private var callCount = 0
    private var movieCallCount = 0

    init(mode: Mode) {
        self.mode = mode
    }

    func get<T: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> T {
        let isGenres = endpoint.path == TMDBEndpoint.genres.endpoint.path
        let isMovieList = endpoint.path == TMDBEndpoint.discover(genreID: 28, page: 1).endpoint.path
        let isReviews = endpoint.path.hasSuffix("/reviews")
        let isDetail = endpoint.path.hasPrefix("/movie/")
            && endpoint.path.split(separator: "/").count == 2

        guard isGenres || isMovieList || isDetail || isReviews else {
            throw StubAPIClientError.unsupportedEndpoint(endpoint)
        }

        switch mode {
        case .offline:
            throw NetworkError.notConnected
        case .movieListFailure:
            if isMovieList { throw NetworkError.serverError }
            return try Self.decode(Self.json(isMovieList: isMovieList, isDetail: isDetail, isReviews: isReviews))
        case .movieListFailFirst:
            if isMovieList {
                movieCallCount += 1
                if movieCallCount == 1 { throw NetworkError.serverError }
                return try Self.decode(Self.moviesJSON)
            }
            return try Self.decode(Self.json(isMovieList: false, isDetail: isDetail, isReviews: isReviews))
        case .movieDetailFailure:
            if isDetail { throw NetworkError.serverError }
            return try Self.decode(Self.json(isMovieList: isMovieList, isDetail: false, isReviews: isReviews))
        case .reviewListFailure:
            if isReviews { throw NetworkError.serverError }
            return try Self.decode(Self.json(isMovieList: isMovieList, isDetail: isDetail, isReviews: false))
        case .online, .successThenFailure, .failureThenSuccess:
            callCount += 1
        }

        switch mode {
        case .online:
            return try Self.decode(Self.json(isMovieList: isMovieList, isDetail: isDetail, isReviews: isReviews))
        case .successThenFailure:
            if callCount == 1 {
                return try Self.decode(Self.json(isMovieList: isMovieList, isDetail: isDetail, isReviews: isReviews))
            }
            throw NetworkError.serverError
        case .failureThenSuccess:
            if callCount == 1 {
                throw NetworkError.serverError
            }
            return try Self.decode(Self.json(isMovieList: isMovieList, isDetail: isDetail, isReviews: isReviews))
        case .offline, .movieListFailure, .movieListFailFirst, .movieDetailFailure, .reviewListFailure:
            throw NetworkError.notConnected
        }
    }

    private static func json(isMovieList: Bool, isDetail: Bool, isReviews: Bool) -> String {
        if isReviews { return reviewsJSON }
        if isDetail { return detailJSON }
        if isMovieList { return moviesJSON }
        return genresJSON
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

    private static let detailJSON = """
    {
      "id": 76341,
      "title": "Mad Max: Fury Road",
      "poster_path": null,
      "backdrop_path": null,
      "tagline": "What a lovely day.",
      "vote_average": 7.9,
      "release_date": "2015-05-15",
      "runtime": 120,
      "genres": [
        { "id": 28, "name": "Action" }
      ],
      "overview": "An apocalyptic story of survival."
    }
    """

    private static let reviewsJSON = """
    {
      "id": 76341,
      "page": 1,
      "results": [
        {
          "author": "Goddard",
          "author_details": {
            "name": "",
            "username": "Goddard",
            "avatar_path": null,
            "rating": null
          },
          "content": "Pretty awesome movie. It shows what one crazy person can convince other crazy people to do. Everyone needs something to believe in. This review is long enough to need expansion in the interface so readers can choose to see the rest.",
          "created_at": "2018-06-09T17:51:53.359Z",
          "id": "5b1c13b9c3a36848f2026384",
          "updated_at": "2021-06-23T15:58:09.421Z",
          "url": "https://www.themoviedb.org/review/5b1c13b9c3a36848f2026384"
        }
      ],
      "total_pages": 1,
      "total_results": 1
    }
    """
}
#endif
