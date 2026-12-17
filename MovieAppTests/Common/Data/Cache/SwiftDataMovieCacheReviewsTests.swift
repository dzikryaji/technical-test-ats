import Foundation
import SwiftData
import Testing
@testable import MovieApp

struct SwiftDataMovieCacheReviewsTests {
    private let fetchedAt = Date(timeIntervalSince1970: 1_700_000_000)

    private let first = Review(
        id: "r1",
        author: "First",
        content: "First review",
        avatarURL: nil,
        createdAt: "2018-06-09T17:51:53.359Z"
    )
    private let second = Review(
        id: "r2",
        author: "Second",
        content: "Second review",
        avatarURL: URL(string: "https://example.com/avatar.jpg"),
        createdAt: "2018-07-05T13:22:41.754Z"
    )

    @Test
    func returnsNilWhenReviewPageIsMissing() async throws {
        let cache = try makeCache()

        let cached = try await cache.reviews(movieID: 76341, page: 1)

        #expect(cached == nil)
    }

    @Test
    func savesAndReadsReviewPageInOrder() async throws {
        let cache = try makeCache()

        try await cache.saveReviews([first, second], movieID: 76341, page: 1, totalPages: 2, fetchedAt: fetchedAt)
        let cached = try #require(try await cache.reviews(movieID: 76341, page: 1))

        #expect(cached.reviews == [first, second])
        #expect(cached.totalPages == 2)
        #expect(cached.fetchedAt == fetchedAt)
    }

    @Test
    func upsertsReviewsByID() async throws {
        let cache = try makeCache()
        let updated = Review(
            id: "r1",
            author: "Updated",
            content: "Updated content",
            avatarURL: nil,
            createdAt: "2019-01-01T00:00:00.000Z"
        )

        try await cache.saveReviews([first], movieID: 76341, page: 1, totalPages: 1, fetchedAt: fetchedAt)
        try await cache.saveReviews([updated], movieID: 76341, page: 2, totalPages: 2, fetchedAt: fetchedAt)

        let pageOne = try #require(try await cache.reviews(movieID: 76341, page: 1))
        let pageTwo = try #require(try await cache.reviews(movieID: 76341, page: 2))

        #expect(pageOne.reviews == [updated])
        #expect(pageTwo.reviews == [updated])
    }

    private func makeCache() throws -> SwiftDataMovieCache {
        let schema = Schema([
            CachedGenre.self,
            CachedMovie.self,
            CachedPageRecord.self,
            CachedMovieDetail.self,
            CachedReview.self,
            CachedReviewPageRecord.self,
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        return SwiftDataMovieCache(modelContainer: container)
    }
}
