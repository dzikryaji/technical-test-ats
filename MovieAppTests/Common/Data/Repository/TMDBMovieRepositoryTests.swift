import Foundation
import Testing
@testable import MovieApp

struct TMDBMovieRepositoryTests {
    private let now = Date(timeIntervalSince1970: 1_700_000_000)
    private let genres = [Genre(id: 28, name: "Action"), Genre(id: 35, name: "Comedy")]

    @Test
    func returnsFreshCacheWithoutNetworkCall() async throws {
        let cached = CachedGenres(genres: genres, fetchedAt: now.addingTimeInterval(-24 * 60 * 60))
        let apiClient = MockAPIClient(result: .failure(NetworkError.notConnected))
        let cache = MockMovieCache(cached: cached)
        let repository = makeRepository(apiClient: apiClient, cache: cache)

        let loaded = try await repository.genres()

        #expect(loaded.value == genres)
        #expect(loaded.isFromCache == false)
        #expect(await apiClient.requestCount() == 0)
        #expect(await cache.savedRecords().isEmpty)
    }

    @Test
    func refreshesExpiredCacheAndWritesThrough() async throws {
        let cached = CachedGenres(genres: genres, fetchedAt: now.addingTimeInterval(-8 * 24 * 60 * 60))
        let response = GenreResponseDTO(genres: [GenreDTO(id: 18, name: "Drama")])
        let apiClient = MockAPIClient(result: .success(response))
        let cache = MockMovieCache(cached: cached)
        let repository = makeRepository(apiClient: apiClient, cache: cache)

        let loaded = try await repository.genres()

        #expect(loaded.value == [Genre(id: 18, name: "Drama")])
        #expect(loaded.isFromCache == false)
        #expect(await apiClient.requestCount() == 1)
        #expect(await cache.savedRecords() == [CachedGenres(genres: loaded.value, fetchedAt: now)])
    }

    @Test
    func fallsBackToExpiredCacheWhenNetworkFails() async throws {
        let cached = CachedGenres(genres: genres, fetchedAt: now.addingTimeInterval(-8 * 24 * 60 * 60))
        let apiClient = MockAPIClient(result: .failure(NetworkError.notConnected))
        let cache = MockMovieCache(cached: cached)
        let repository = makeRepository(apiClient: apiClient, cache: cache)

        let loaded = try await repository.genres()

        #expect(loaded.value == genres)
        #expect(loaded.isFromCache == true)
        #expect(await apiClient.requestCount() == 1)
    }

    @Test
    func throwsWhenNetworkFailsWithoutCache() async throws {
        let apiClient = MockAPIClient(result: .failure(NetworkError.notConnected))
        let cache = MockMovieCache()
        let repository = makeRepository(apiClient: apiClient, cache: cache)

        await #expect(throws: NetworkError.notConnected) {
            try await repository.genres()
        }
    }

    @Test
    func returnsNetworkResultWhenCacheWriteFails() async throws {
        let response = GenreResponseDTO(genres: [GenreDTO(id: 28, name: "Action")])
        let apiClient = MockAPIClient(result: .success(response))
        let cache = MockMovieCache()
        await cache.setSaveError(NetworkError.transport)
        let repository = makeRepository(apiClient: apiClient, cache: cache)

        let loaded = try await repository.genres()

        #expect(loaded.value == [Genre(id: 28, name: "Action")])
        #expect(loaded.isFromCache == false)
        #expect(await cache.savedRecords().isEmpty)
    }

    private func makeRepository(apiClient: MockAPIClient, cache: MockMovieCache) -> TMDBMovieRepository {
        TMDBMovieRepository(
            apiClient: apiClient,
            cache: cache,
            now: { now }
        )
    }
}
