import Foundation
import Testing
@testable import MovieApp

@Suite("URLSessionAPIClient", .serialized)
struct URLSessionAPIClientTests {
    @Test
    func buildsRequestWithPathQueryItemsAndAuthorization() async throws {
        let captured = LockedBox<URLRequest?>(nil)

        MockURLProtocol.handler = { request in
            captured.value = request
            let response = try MockURLProtocol.response(for: request, statusCode: 200)
            let data = Data(#"{"genres":[{"id":28,"name":"Action"}]}"#.utf8)
            return (response, data)
        }

        let client = try makeClient()
        let response: GenreResponseDTO = try await client.get(TMDBEndpoint.genres.endpoint)

        #expect(response.genres == [GenreDTO(id: 28, name: "Action")])

        let request = try #require(captured.value)
        let url = try #require(request.url)
        let components = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false))
        #expect(components.path == "/3/genre/movie/list")
        #expect(components.queryItems == [URLQueryItem(name: "language", value: "en")])
        #expect(request.httpMethod == "GET")
        #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer test-token")
        #expect(request.value(forHTTPHeaderField: "accept") == "application/json")
    }

    @Test
    func mapsUnauthorizedStatus() async throws {
        try await expectStatusMapping(401, error: .unauthorized)
    }

    @Test
    func mapsNotFoundStatus() async throws {
        try await expectStatusMapping(404, error: .notFound)
    }

    @Test
    func mapsRateLimitedStatus() async throws {
        try await expectStatusMapping(429, error: .rateLimited)
    }

    @Test
    func mapsServerErrorStatus() async throws {
        try await expectStatusMapping(500, error: .serverError)
    }

    @Test
    func mapsUnhandledStatus() async throws {
        try await expectStatusMapping(418, error: .httpStatus(418))
    }

    @Test
    func mapsDecodingFailure() async throws {
        MockURLProtocol.handler = { request in
            let response = try MockURLProtocol.response(for: request, statusCode: 200)
            return (response, Data(#"{"unexpected":true}"#.utf8))
        }

        let client = try makeClient()

        await #expect(throws: NetworkError.decodingFailed) {
            let _: GenreResponseDTO = try await client.get(TMDBEndpoint.genres.endpoint)
        }
    }

    @Test
    func mapsMissingConnection() async throws {
        MockURLProtocol.handler = { _ in
            throw URLError(.notConnectedToInternet)
        }

        let client = try makeClient()

        await #expect(throws: NetworkError.notConnected) {
            let _: GenreResponseDTO = try await client.get(TMDBEndpoint.genres.endpoint)
        }
    }

    @Test
    func rethrowsCancellationWithoutMapping() async throws {
        MockURLProtocol.handler = { _ in
            throw URLError(.cancelled)
        }

        let client = try makeClient()

        await #expect(throws: CancellationError.self) {
            let _: GenreResponseDTO = try await client.get(TMDBEndpoint.genres.endpoint)
        }
    }

    private func expectStatusMapping(_ statusCode: Int, error: NetworkError) async throws {
        MockURLProtocol.handler = { request in
            let response = try MockURLProtocol.response(for: request, statusCode: statusCode)
            return (response, Data())
        }

        let client = try makeClient()

        await #expect(throws: error) {
            let _: GenreResponseDTO = try await client.get(TMDBEndpoint.genres.endpoint)
        }
    }

    private func makeClient() throws -> URLSessionAPIClient {
        let baseURL = try #require(URL(string: "https://api.themoviedb.org/3"))
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]
        let session = URLSession(configuration: configuration)
        return URLSessionAPIClient(baseURL: baseURL, accessToken: "test-token", session: session)
    }

    @Test
    func mapsMalformedJSONForGenres() async throws {
        try await expectDecodingFailure(endpoint: TMDBEndpoint.genres.endpoint, as: GenreResponseDTO.self)
    }

    @Test
    func mapsMalformedJSONForDiscoverMovies() async throws {
        try await expectDecodingFailure(endpoint: TMDBEndpoint.discover(genreID: 1, page: 1).endpoint, as: PagedResponseDTO<MovieDTO>.self)
    }

    @Test
    func mapsMalformedJSONForMovieDetail() async throws {
        try await expectDecodingFailure(endpoint: TMDBEndpoint.movieDetail(id: 1).endpoint, as: MovieDetailDTO.self)
    }

    @Test
    func mapsMalformedJSONForReviews() async throws {
        try await expectDecodingFailure(endpoint: TMDBEndpoint.reviews(movieID: 1, page: 1).endpoint, as: PagedResponseDTO<ReviewDTO>.self)
    }

    @Test
    func mapsMalformedJSONForVideos() async throws {
        try await expectDecodingFailure(endpoint: TMDBEndpoint.videos(movieID: 1).endpoint, as: VideoResponseDTO.self)
    }

    private func expectDecodingFailure<T: Decodable & Sendable>(endpoint: Endpoint, as type: T.Type) async throws {
        MockURLProtocol.handler = { request in
            let response = try MockURLProtocol.response(for: request, statusCode: 200)
            return (response, Data(#"{"unexpected":true}"#.utf8))
        }

        let client = try makeClient()

        await #expect(throws: NetworkError.decodingFailed) {
            let _: T = try await client.get(endpoint)
        }
    }
}
