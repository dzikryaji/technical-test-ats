import Foundation
import SwiftData
import Testing
@testable import MovieApp

struct SwiftDataMovieCacheDetailTests {
    private let fetchedAt = Date(timeIntervalSince1970: 1_700_000_000)

    private var detail: MovieDetail {
        MovieDetail(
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
    }

    @Test
    func returnsNilWhenDetailIsMissing() async throws {
        let cache = try makeCache()

        let cached = try await cache.movieDetail(id: 76341)

        #expect(cached == nil)
    }

    @Test
    func savesAndReadsEveryDetailField() async throws {
        let cache = try makeCache()

        try await cache.saveMovieDetail(detail, fetchedAt: fetchedAt)
        let cached = try #require(try await cache.movieDetail(id: 76341))

        #expect(cached.detail == detail)
        #expect(cached.fetchedAt == fetchedAt)
    }

    @Test
    func upsertsDetailByID() async throws {
        let cache = try makeCache()
        let updated = MovieDetail(
            id: 76341,
            title: "Updated title",
            posterPath: nil,
            backdropPath: nil,
            tagline: "",
            voteAverage: 6.5,
            releaseDate: "2016-01-01",
            runtime: nil,
            genres: [],
            overview: ""
        )

        try await cache.saveMovieDetail(detail, fetchedAt: fetchedAt)
        try await cache.saveMovieDetail(updated, fetchedAt: fetchedAt)
        let cached = try #require(try await cache.movieDetail(id: 76341))

        #expect(cached.detail == updated)
    }

    private func makeCache() throws -> SwiftDataMovieCache {
        let schema = Schema([
            CachedGenre.self,
            CachedMovie.self,
            CachedPageRecord.self,
            CachedMovieDetail.self,
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        return SwiftDataMovieCache(modelContainer: container)
    }
}
