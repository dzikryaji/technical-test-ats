import Foundation
import Testing
@testable import MovieApp

struct ReviewListInteractorTests {
    @Test
    func forwardsReviewRequestToRepository() async throws {
        let repository = StubMovieRepository()
        let review = Review(id: "r1", author: "A", content: "C", avatarURL: nil, createdAt: "2020-01-01")
        await repository.setReviewsResult(.success(Page(items: [review], page: 1, totalPages: 1, isFromCache: false)))
        let interactor = ReviewListInteractor(repository: repository)

        let page = try await interactor.reviews(movieID: 99, page: 2)

        #expect(page.items == [review])
        let call = await repository.reviewsCall()
        #expect(call?.0 == 99)
        #expect(call?.1 == 2)
    }
}
