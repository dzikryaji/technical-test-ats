import Foundation
import Testing
@testable import MovieApp

struct MovieRepositoryReviewsTests {
    private let now = Date(timeIntervalSince1970: 1_700_000_000)
    private let reviews = [
        Review(
            id: "r1",
            author: "First",
            content: "First review",
            avatarURL: nil,
            createdAt: "2018-06-09T17:51:53.359Z"
        ),
    ]

    private var response: PagedResponseDTO<ReviewDTO> {
        PagedResponseDTO(
            page: 1,
            results: [
                ReviewDTO(
                    id: "r2",
                    author: "Network",
                    authorDetails: .init(avatarPath: nil),
                    content: "Network review",
                    createdAt: "2018-07-05T13:22:41.754Z"
                ),
            ],
            totalPages: 3
        )
    }

    @Test
    func returnsFreshCachedReviewsWithoutNetworkCall() async throws {
        let cached = CachedReviews(reviews: reviews, totalPages: 2, fetchedAt: now.addingTimeInterval(-60 * 60))
        let apiClient = MockAPIClient(result: .failure(NetworkError.notConnected))
        let cache = MockMovieCache()
        await cacheSave(cache: cache, cached: cached)
        let repository = makeRepository(apiClient: apiClient, cache: cache)

        let page = try await repository.reviews(movieID: 76341, page: 1)

        #expect(page.items == reviews)
        #expect(page.totalPages == 2)
        #expect(page.isFromCache == false)
        #expect(await apiClient.requestCount() == 0)
    }

    @Test
    func refreshesExpiredReviewsAndWritesThrough() async throws {
        let cached = CachedReviews(reviews: reviews, totalPages: 2, fetchedAt: now.addingTimeInterval(-25 * 60 * 60))
        let apiClient = MockAPIClient(result: .success(response))
        let cache = MockMovieCache()
        await cacheSave(cache: cache, cached: cached)
        let repository = makeRepository(apiClient: apiClient, cache: cache)

        let page = try await repository.reviews(movieID: 76341, page: 1)

        #expect(page.items.count == 1)
        #expect(page.items.first?.id == "r2")
        #expect(page.totalPages == 3)
        #expect(page.isFromCache == false)
        #expect(await apiClient.requestCount() == 1)
        #expect(await cache.savedReviewPages().last?.reviews.first?.id == "r2")
    }

    @Test
    func fallsBackToCachedReviewsWhenNetworkFails() async throws {
        let cached = CachedReviews(reviews: reviews, totalPages: 2, fetchedAt: now.addingTimeInterval(-25 * 60 * 60))
        let apiClient = MockAPIClient(result: .failure(NetworkError.notConnected))
        let cache = MockMovieCache()
        await cacheSave(cache: cache, cached: cached)
        let repository = makeRepository(apiClient: apiClient, cache: cache)

        let page = try await repository.reviews(movieID: 76341, page: 1)

        #expect(page.items == reviews)
        #expect(page.isFromCache == true)
    }

    @Test
    func throwsWhenNetworkFailsWithoutCachedReviews() async throws {
        let apiClient = MockAPIClient(result: .failure(NetworkError.serverError))
        let repository = makeRepository(apiClient: apiClient, cache: MockMovieCache())

        await #expect(throws: NetworkError.serverError) {
            _ = try await repository.reviews(movieID: 76341, page: 1)
        }
    }

    private func makeRepository(apiClient: MockAPIClient, cache: MockMovieCache) -> TMDBMovieRepository {
        TMDBMovieRepository(apiClient: apiClient, cache: cache, now: { now })
    }

    private func cacheSave(cache: MockMovieCache, cached: CachedReviews) async {
        try? await cache.saveReviews(cached.reviews, movieID: 76341, page: 1, totalPages: cached.totalPages, fetchedAt: cached.fetchedAt)
    }
}
