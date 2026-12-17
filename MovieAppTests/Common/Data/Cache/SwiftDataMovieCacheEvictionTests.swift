import Foundation
import SwiftData
import Testing
@testable import MovieApp

struct SwiftDataMovieCacheEvictionTests {
    @Test
    func evictsRecordsOlderThanCutoff() async throws {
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

        let old = Date(timeIntervalSince1970: 1_000)
        let fresh = Date(timeIntervalSince1970: 2_000_000)
        try await cache.saveGenres([Genre(id: 1, name: "Action")], fetchedAt: old)
        try await cache.saveMovieDetail(
            MovieDetail(
                id: 1,
                title: "Old",
                posterPath: nil,
                backdropPath: nil,
                tagline: "",
                voteAverage: 0,
                releaseDate: "",
                runtime: nil,
                genres: [],
                overview: ""
            ),
            fetchedAt: old
        )
        try await cache.saveGenres([Genre(id: 2, name: "Drama")], fetchedAt: fresh)

        try await cache.evictExpired(before: Date(timeIntervalSince1970: 500_000))

        let genres = try await cache.genres()
        #expect(genres?.genres == [Genre(id: 2, name: "Drama")])
        let detail = try await cache.movieDetail(id: 1)
        #expect(detail == nil)
    }

    @Test
    func keepsRecordsYoungerThan30DaysAndRemovesOlder() async throws {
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
        let now = Date(timeIntervalSince1970: 2_000_000)
        let cutoff = now.addingTimeInterval(-30 * 24 * 60 * 60)

        let context = ModelContext(container)
        context.insert(CachedGenre(id: 1, name: "Old", fetchedAt: cutoff.addingTimeInterval(-1)))
        context.insert(CachedGenre(id: 2, name: "Fresh", fetchedAt: cutoff.addingTimeInterval(1)))
        try context.save()

        try await cache.evictExpired(before: cutoff)

        let genres = try #require(try await cache.genres())
        #expect(genres.genres == [Genre(id: 2, name: "Fresh")])
    }
}
