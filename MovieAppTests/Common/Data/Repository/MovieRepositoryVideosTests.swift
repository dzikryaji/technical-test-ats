import Foundation
import Testing
@testable import MovieApp

struct MovieRepositoryVideosTests {
    private let now = Date(timeIntervalSince1970: 1_700_000_000)
    private let videos = [Video(id: "1", name: "Trailer", key: "abc", site: "YouTube", type: "Trailer", official: true)]

    @Test
    func returnsFreshCachedVideosWithoutNetworkCall() async throws {
        let cache = MockMovieCache()
        await cacheSave(cache: cache, videos: videos, fetchedAt: now.addingTimeInterval(-60 * 60))
        let apiClient = MockAPIClient(result: .failure(NetworkError.notConnected))
        let repository = TMDBMovieRepository(apiClient: apiClient, cache: cache, now: { now })

        let loaded = try await repository.videos(movieID: 76341)

        #expect(loaded.value == videos)
        #expect(loaded.isFromCache == false)
        #expect(await apiClient.requestCount() == 0)
    }

    @Test
    func refreshesStaleVideosAndWritesThrough() async throws {
        let cache = MockMovieCache()
        await cacheSave(cache: cache, videos: videos, fetchedAt: now.addingTimeInterval(-25 * 60 * 60))
        let response = VideoResponseDTO(results: [VideoDTO(id: "2", name: "New", key: "def", site: "YouTube", type: "Trailer", official: true)])
        let apiClient = MockAPIClient(result: .success(response))
        let repository = TMDBMovieRepository(apiClient: apiClient, cache: cache, now: { now })

        let loaded = try await repository.videos(movieID: 76341)

        #expect(loaded.value.first?.id == "2")
        #expect(loaded.isFromCache == false)
        #expect(await cache.savedVideos().count == 2)
    }

    @Test
    func fallsBackToStaleVideosWhenNetworkFails() async throws {
        let cache = MockMovieCache()
        await cacheSave(cache: cache, videos: videos, fetchedAt: now.addingTimeInterval(-25 * 60 * 60))
        let apiClient = MockAPIClient(result: .failure(NetworkError.notConnected))
        let repository = TMDBMovieRepository(apiClient: apiClient, cache: cache, now: { now })

        let loaded = try await repository.videos(movieID: 76341)

        #expect(loaded.value == videos)
        #expect(loaded.isFromCache == true)
    }

    @Test
    func throwsWhenNetworkFailsWithoutCache() async throws {
        let apiClient = MockAPIClient(result: .failure(NetworkError.serverError))
        let repository = TMDBMovieRepository(apiClient: apiClient, cache: MockMovieCache(), now: { now })

        await #expect(throws: NetworkError.serverError) {
            _ = try await repository.videos(movieID: 76341)
        }
    }

    private func cacheSave(cache: MockMovieCache, videos: [Video], fetchedAt: Date) async {
        try? await cache.saveVideos(videos, movieID: 76341, fetchedAt: fetchedAt)
    }
}
