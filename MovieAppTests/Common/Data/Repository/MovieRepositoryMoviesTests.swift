import Foundation
import Testing
@testable import MovieApp

struct MovieRepositoryMoviesTests {
    private let now = Date(timeIntervalSince1970: 1_700_000_000)
    private let movies = [
        Movie(
            id: 1,
            title: "First",
            posterPath: nil,
            releaseDate: "2020-01-01",
            voteAverage: 7,
            overview: ""
        ),
        Movie(
            id: 2,
            title: "Second",
            posterPath: nil,
            releaseDate: "2020-01-02",
            voteAverage: 8,
            overview: ""
        ),
    ]

    private var response: PagedResponseDTO<MovieDTO> {
        PagedResponseDTO(
            page: 1,
            results: [
                MovieDTO(
                    id: 3,
                    title: "Network movie",
                    posterPath: nil,
                    releaseDate: "2021-01-01",
                    voteAverage: 6.5,
                    overview: "Overview"
                ),
            ],
            totalPages: 4
        )
    }

    @Test
    func returnsFreshCachedPageWithoutNetworkCall() async throws {
        let cached = CachedMovies(
            movies: movies,
            totalPages: 2,
            fetchedAt: now.addingTimeInterval(-30 * 60)
        )
        let apiClient = MockAPIClient(result: .failure(NetworkError.notConnected))
        let cache = MockMovieCache(cachedMovies: cached)
        let repository = makeRepository(apiClient: apiClient, cache: cache)

        let page = try await repository.movies(genreID: 28, page: 1, forceRefresh: false)

        #expect(page.items == movies)
        #expect(page.page == 1)
        #expect(page.totalPages == 2)
        #expect(page.isFromCache == false)
        #expect(await apiClient.requestCount() == 0)
    }

    @Test
    func refreshesExpiredPageAndWritesThrough() async throws {
        let cached = CachedMovies(
            movies: movies,
            totalPages: 2,
            fetchedAt: now.addingTimeInterval(-2 * 60 * 60)
        )
        let apiClient = MockAPIClient(result: .success(response))
        let cache = MockMovieCache(cachedMovies: cached)
        let repository = makeRepository(apiClient: apiClient, cache: cache)

        let page = try await repository.movies(genreID: 28, page: 1, forceRefresh: false)

        #expect(page.items == [
            Movie(
                id: 3,
                title: "Network movie",
                posterPath: nil,
                releaseDate: "2021-01-01",
                voteAverage: 6.5,
                overview: "Overview"
            ),
        ])
        #expect(page.totalPages == 4)
        #expect(await apiClient.requestCount() == 1)
        #expect(await cache.savedMoviePages() == [
            CachedMovies(movies: page.items, totalPages: 4, fetchedAt: now),
        ])
    }

    @Test
    func fallsBackToCachedPageWhenNetworkFails() async throws {
        let cached = CachedMovies(
            movies: movies,
            totalPages: 2,
            fetchedAt: now.addingTimeInterval(-2 * 60 * 60)
        )
        let apiClient = MockAPIClient(result: .failure(NetworkError.notConnected))
        let cache = MockMovieCache(cachedMovies: cached)
        let repository = makeRepository(apiClient: apiClient, cache: cache)

        let page = try await repository.movies(genreID: 28, page: 1, forceRefresh: false)

        #expect(page.items == movies)
        #expect(page.isFromCache == true)
    }

    @Test
    func throwsWhenNetworkFailsWithoutCachedPage() async throws {
        let apiClient = MockAPIClient(result: .failure(NetworkError.serverError))
        let repository = makeRepository(apiClient: apiClient, cache: MockMovieCache())

        await #expect(throws: NetworkError.serverError) {
            _ = try await repository.movies(genreID: 28, page: 1, forceRefresh: false)
        }
    }

    @Test
    func forceRefreshClearsGenrePagesAfterSuccessfulFetch() async throws {
        let apiClient = MockAPIClient(result: .success(response))
        let cache = MockMovieCache()
        let repository = makeRepository(apiClient: apiClient, cache: cache)

        let page = try await repository.movies(genreID: 28, page: 1, forceRefresh: true)

        #expect(page.items.count == 1)
        #expect(await cache.clearedGenres() == [28])
        #expect(await apiClient.requestCount() == 1)
    }

    @Test
    func forceRefreshFailureKeepsOldCachedPages() async throws {
        let cached = CachedMovies(
            movies: movies,
            totalPages: 2,
            fetchedAt: now.addingTimeInterval(-30 * 60)
        )
        let apiClient = MockAPIClient(result: .failure(NetworkError.serverError))
        let cache = MockMovieCache(cachedMovies: cached)
        let repository = makeRepository(apiClient: apiClient, cache: cache)

        let page = try await repository.movies(genreID: 28, page: 1, forceRefresh: true)

        #expect(page.items == movies)
        #expect(page.isFromCache == true)
        #expect(await cache.clearedGenres().isEmpty)
    }

    @Test
    func returnsNetworkResultWhenPageWriteFails() async throws {
        let apiClient = MockAPIClient(result: .success(response))
        let cache = MockMovieCache()
        await cache.setSaveError(NetworkError.transport)
        let repository = makeRepository(apiClient: apiClient, cache: cache)

        let page = try await repository.movies(genreID: 28, page: 1, forceRefresh: false)

        #expect(page.items.count == 1)
        #expect(page.isFromCache == false)
        #expect(await cache.savedMoviePages().isEmpty)
    }

    private func makeRepository(apiClient: MockAPIClient, cache: MockMovieCache) -> TMDBMovieRepository {
        TMDBMovieRepository(apiClient: apiClient, cache: cache, now: { now })
    }
}
