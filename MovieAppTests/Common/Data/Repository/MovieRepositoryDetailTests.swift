import Foundation
import Testing
@testable import MovieApp

struct MovieRepositoryDetailTests {
    private let now = Date(timeIntervalSince1970: 1_700_000_000)

    private let detail = MovieDetail(
        id: 76341,
        title: "Mad Max: Fury Road",
        posterPath: "/poster.jpg",
        backdropPath: "/backdrop.jpg",
        tagline: "What a lovely day.",
        voteAverage: 7.9,
        releaseDate: "2015-05-15",
        runtime: 120,
        genres: [Genre(id: 28, name: "Action")],
        overview: "An apocalyptic story of survival."
    )

    private var response: MovieDetailDTO {
        MovieDetailDTO(
            id: 76341,
            title: "Mad Max: Fury Road",
            posterPath: "/poster.jpg",
            backdropPath: "/backdrop.jpg",
            tagline: "What a lovely day.",
            voteAverage: 7.9,
            releaseDate: "2015-05-15",
            runtime: 120,
            genres: [GenreDTO(id: 28, name: "Action")],
            overview: "An apocalyptic story of survival."
        )
    }

    @Test
    func returnsFreshCachedDetailWithoutNetworkCall() async throws {
        let cached = CachedDetail(detail: detail, fetchedAt: now.addingTimeInterval(-60 * 60))
        let apiClient = MockAPIClient(result: .failure(NetworkError.notConnected))
        let cache = MockMovieCache(cachedDetail: cached)
        let repository = makeRepository(apiClient: apiClient, cache: cache)

        let loaded = try await repository.movieDetail(id: 76341)

        #expect(loaded.value == detail)
        #expect(loaded.isFromCache == false)
        #expect(await apiClient.requestCount() == 0)
    }

    @Test
    func refreshesExpiredDetailAndWritesThrough() async throws {
        let cached = CachedDetail(detail: detail, fetchedAt: now.addingTimeInterval(-25 * 60 * 60))
        let apiClient = MockAPIClient(result: .success(response))
        let cache = MockMovieCache(cachedDetail: cached)
        let repository = makeRepository(apiClient: apiClient, cache: cache)

        let loaded = try await repository.movieDetail(id: 76341)

        #expect(loaded.value == detail)
        #expect(loaded.isFromCache == false)
        #expect(await apiClient.requestCount() == 1)
        #expect(await cache.savedMovieDetails() == [detail])
    }

    @Test
    func fallsBackToCachedDetailWhenNetworkFails() async throws {
        let cached = CachedDetail(detail: detail, fetchedAt: now.addingTimeInterval(-25 * 60 * 60))
        let apiClient = MockAPIClient(result: .failure(NetworkError.notConnected))
        let cache = MockMovieCache(cachedDetail: cached)
        let repository = makeRepository(apiClient: apiClient, cache: cache)

        let loaded = try await repository.movieDetail(id: 76341)

        #expect(loaded.value == detail)
        #expect(loaded.isFromCache == true)
    }

    @Test
    func throwsWhenNetworkFailsWithoutCachedDetail() async throws {
        let apiClient = MockAPIClient(result: .failure(NetworkError.serverError))
        let repository = makeRepository(apiClient: apiClient, cache: MockMovieCache())

        await #expect(throws: NetworkError.serverError) {
            _ = try await repository.movieDetail(id: 76341)
        }
    }

    @Test
    func returnsNetworkResultWhenDetailWriteFails() async throws {
        let apiClient = MockAPIClient(result: .success(response))
        let cache = MockMovieCache()
        await cache.setSaveError(NetworkError.transport)
        let repository = makeRepository(apiClient: apiClient, cache: cache)

        let loaded = try await repository.movieDetail(id: 76341)

        #expect(loaded.value == detail)
        #expect(loaded.isFromCache == false)
        #expect(await cache.savedMovieDetails().isEmpty)
    }

    private func makeRepository(apiClient: MockAPIClient, cache: MockMovieCache) -> TMDBMovieRepository {
        TMDBMovieRepository(apiClient: apiClient, cache: cache, now: { now })
    }
}
