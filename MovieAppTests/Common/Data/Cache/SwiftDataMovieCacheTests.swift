import Foundation
import SwiftData
import Testing
@testable import MovieApp

struct SwiftDataMovieCacheTests {
    @Test
    func returnsNilWhenCacheIsEmpty() async throws {
        let cache = try makeCache()

        let cached = try await cache.genres()

        #expect(cached == nil)
    }

    @Test
    func savesAndReadsGenres() async throws {
        let cache = try makeCache()
        let fetchedAt = Date(timeIntervalSince1970: 1_700_000_000)
        let genres = [Genre(id: 35, name: "Comedy"), Genre(id: 28, name: "Action")]

        try await cache.saveGenres(genres, fetchedAt: fetchedAt)
        let cached = try await cache.genres()

        #expect(cached?.genres == [Genre(id: 28, name: "Action"), Genre(id: 35, name: "Comedy")])
        #expect(cached?.fetchedAt == fetchedAt)
    }

    @Test
    func replacesExistingGenres() async throws {
        let cache = try makeCache()
        let firstDate = Date(timeIntervalSince1970: 1_700_000_000)
        let secondDate = Date(timeIntervalSince1970: 1_600_000_000)

        try await cache.saveGenres([Genre(id: 28, name: "Action")], fetchedAt: firstDate)
        try await cache.saveGenres(
            [Genre(id: 18, name: "Drama"), Genre(id: 35, name: "Comedy")],
            fetchedAt: secondDate
        )
        let cached = try await cache.genres()

        #expect(cached?.genres == [Genre(id: 35, name: "Comedy"), Genre(id: 18, name: "Drama")])
        #expect(cached?.fetchedAt == secondDate)
    }

    private func makeCache() throws -> SwiftDataMovieCache {
        let schema = Schema([CachedGenre.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        return SwiftDataMovieCache(modelContainer: container)
    }
}
