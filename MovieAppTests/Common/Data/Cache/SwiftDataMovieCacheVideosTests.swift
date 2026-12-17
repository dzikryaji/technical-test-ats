import Foundation
import SwiftData
import Testing
@testable import MovieApp

struct SwiftDataMovieCacheVideosTests {
    @Test
    func savesReadsAndReplacesVideos() async throws {
        let schema = Schema([
            CachedGenre.self,
            CachedMovie.self,
            CachedPageRecord.self,
            CachedMovieDetail.self,
            CachedReview.self,
            CachedReviewPageRecord.self,
            CachedVideoList.self,
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        let cache = SwiftDataMovieCache(modelContainer: container)
        let fetchedAt = Date(timeIntervalSince1970: 100)

        let videos = [Video(id: "1", name: "Trailer", key: "abc", site: "YouTube", type: "Trailer", official: true)]
        try await cache.saveVideos(videos, movieID: 76341, fetchedAt: fetchedAt)
        let loaded = try #require(try await cache.videos(movieID: 76341))
        #expect(loaded.videos == videos)
        #expect(loaded.fetchedAt == fetchedAt)

        let replaced = [Video(id: "2", name: "Trailer 2", key: "def", site: "YouTube", type: "Trailer", official: false)]
        try await cache.saveVideos(replaced, movieID: 76341, fetchedAt: fetchedAt)
        let loaded2 = try #require(try await cache.videos(movieID: 76341))
        #expect(loaded2.videos == replaced)
    }
}
