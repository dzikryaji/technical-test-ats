import Foundation
import SwiftData
import Testing
@testable import MovieApp

struct SwiftDataMovieCacheMoviesTests {
    private let fetchedAt = Date(timeIntervalSince1970: 1_700_000_000)

    private let first = Movie(
        id: 1,
        title: "First",
        posterPath: "/first.jpg",
        releaseDate: "2020-01-01",
        voteAverage: 7,
        overview: "First overview"
    )
    private let second = Movie(
        id: 2,
        title: "Second",
        posterPath: nil,
        releaseDate: "2020-01-02",
        voteAverage: 8,
        overview: "Second overview"
    )

    @Test
    func returnsNilWhenPageIsMissing() async throws {
        let cache = try makeCache()

        let cached = try await cache.movies(genreID: 28, page: 1)

        #expect(cached == nil)
    }

    @Test
    func savesAndReadsPageWithOrderedMovies() async throws {
        let cache = try makeCache()

        try await cache.saveMovies(
            [first, second],
            genreID: 28,
            page: 1,
            totalPages: 3,
            fetchedAt: fetchedAt
        )
        let cached = try #require(try await cache.movies(genreID: 28, page: 1))

        #expect(cached.movies == [first, second])
        #expect(cached.totalPages == 3)
        #expect(cached.fetchedAt == fetchedAt)
    }

    @Test
    func upsertsMoviesByID() async throws {
        let cache = try makeCache()
        let updated = Movie(
            id: 1,
            title: "Updated",
            posterPath: nil,
            releaseDate: "2021-01-01",
            voteAverage: 9,
            overview: "New overview"
        )

        try await cache.saveMovies([first], genreID: 28, page: 1, totalPages: 2, fetchedAt: fetchedAt)
        try await cache.saveMovies([updated], genreID: 28, page: 2, totalPages: 2, fetchedAt: fetchedAt)
        let pageOne = try #require(try await cache.movies(genreID: 28, page: 1))
        let pageTwo = try #require(try await cache.movies(genreID: 28, page: 2))

        #expect(pageOne.movies == [updated])
        #expect(pageTwo.movies == [updated])
    }

    @Test
    func clearingOneGenreKeepsOtherGenrePages() async throws {
        let cache = try makeCache()

        try await cache.saveMovies([first], genreID: 28, page: 1, totalPages: 1, fetchedAt: fetchedAt)
        try await cache.saveMovies([second], genreID: 35, page: 1, totalPages: 1, fetchedAt: fetchedAt)

        try await cache.clearMoviePages(genreID: 28)

        #expect(try await cache.movies(genreID: 28, page: 1) == nil)
        #expect(try await cache.movies(genreID: 35, page: 1)?.movies == [second])
    }

    private func makeCache() throws -> SwiftDataMovieCache {
        let schema = Schema([CachedGenre.self, CachedMovie.self, CachedPageRecord.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        return SwiftDataMovieCache(modelContainer: container)
    }
}
