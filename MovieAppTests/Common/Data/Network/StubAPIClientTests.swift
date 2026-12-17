#if DEBUG
import Foundation
import Testing
@testable import MovieApp

@Suite("StubAPIClient", .serialized)
struct StubAPIClientTests {
    @Test
    func decodesGenresEndpoint() async throws {
        let client = StubAPIClient(mode: .online)

        let response: GenreResponseDTO = try await client.get(TMDBEndpoint.genres.endpoint)

        #expect(response.genres.count == 3)
        #expect(response.genres.first == GenreDTO(id: 28, name: "Action"))
    }

    @Test
    func offlineThrowsNotConnected() async throws {
        let client = StubAPIClient(mode: .offline)

        await #expect(throws: NetworkError.notConnected) {
            let _: GenreResponseDTO = try await client.get(TMDBEndpoint.genres.endpoint)
        }
    }

    @Test
    func failureThenSuccessRecovers() async throws {
        let client = StubAPIClient(mode: .failureThenSuccess)

        await #expect(throws: NetworkError.serverError) {
            let _: GenreResponseDTO = try await client.get(TMDBEndpoint.genres.endpoint)
        }

        let response: GenreResponseDTO = try await client.get(TMDBEndpoint.genres.endpoint)
        #expect(response.genres.count == 3)
    }

    @Test
    func successThenFailureThrowsOnSecondCall() async throws {
        let client = StubAPIClient(mode: .successThenFailure)

        let first: GenreResponseDTO = try await client.get(TMDBEndpoint.genres.endpoint)
        #expect(first.genres.count == 3)

        await #expect(throws: NetworkError.serverError) {
            let _: GenreResponseDTO = try await client.get(TMDBEndpoint.genres.endpoint)
        }
    }

    @Test
    func decodesDiscoverEndpoint() async throws {
        let client = StubAPIClient(mode: .online)

        let response: PagedResponseDTO<MovieDTO> = try await client.get(
            TMDBEndpoint.discover(genreID: 28, page: 1).endpoint
        )

        #expect(response.results.count == 2)
        #expect(response.totalPages == 1)
    }

    @Test
    func movieListFailureThrowsForDiscover() async throws {
        let client = StubAPIClient(mode: .movieListFailure)

        await #expect(throws: NetworkError.serverError) {
            let _: PagedResponseDTO<MovieDTO> = try await client.get(
                TMDBEndpoint.discover(genreID: 28, page: 1).endpoint
            )
        }
    }

    @Test
    func movieListFailFirstRecoversOnSecondRequest() async throws {
        let client = StubAPIClient(mode: .movieListFailFirst)
        let endpoint = TMDBEndpoint.discover(genreID: 28, page: 1).endpoint

        await #expect(throws: NetworkError.serverError) {
            let _: PagedResponseDTO<MovieDTO> = try await client.get(endpoint)
        }

        let response: PagedResponseDTO<MovieDTO> = try await client.get(endpoint)
        #expect(response.results.count == 2)
    }

    @Test
    func decodesMovieDetailEndpoint() async throws {
        let client = StubAPIClient(mode: .online)

        let response: MovieDetailDTO = try await client.get(
            TMDBEndpoint.movieDetail(id: 76341).endpoint
        )

        #expect(response.id == 76341)
        #expect(response.title == "Mad Max: Fury Road")
        #expect(response.runtime == 120)
    }

    @Test
    func movieDetailFailureThrowsForDetail() async throws {
        let client = StubAPIClient(mode: .movieDetailFailure)

        await #expect(throws: NetworkError.serverError) {
            let _: MovieDetailDTO = try await client.get(
                TMDBEndpoint.movieDetail(id: 76341).endpoint
            )
        }
    }

    @Test
    func decodesReviewsEndpoint() async throws {
        let client = StubAPIClient(mode: .online)

        let response: PagedResponseDTO<ReviewDTO> = try await client.get(
            TMDBEndpoint.reviews(movieID: 76341, page: 1).endpoint
        )

        #expect(response.results.count == 1)
        #expect(response.results.first?.author == "Goddard")
    }

    @Test
    func reviewListFailureThrowsForReviews() async throws {
        let client = StubAPIClient(mode: .reviewListFailure)

        await #expect(throws: NetworkError.serverError) {
            let _: PagedResponseDTO<ReviewDTO> = try await client.get(
                TMDBEndpoint.reviews(movieID: 76341, page: 1).endpoint
            )
        }
    }

    @Test
    func unsupportedEndpointThrows() async throws {
        let client = StubAPIClient(mode: .online)
        let endpoint = Endpoint(path: "/unsupported")

        await #expect(throws: StubAPIClientError.unsupportedEndpoint(endpoint)) {
            let _: GenreResponseDTO = try await client.get(endpoint)
        }
    }
}
#endif
