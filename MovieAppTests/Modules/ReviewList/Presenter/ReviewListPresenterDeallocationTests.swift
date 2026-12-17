import Foundation
import Testing
@testable import MovieApp

@MainActor
struct ReviewListPresenterDeallocationTests {
    @Test
    func presenterDeallocatesAfterRelease() async {
        weak var weakPresenter: ReviewListPresenter?

        autoreleasepool {
            let presenter = ReviewListPresenter(
                movieID: 1,
                interactor: MockReviewListInteractor(results: [.success(Page(items: [], page: 1, totalPages: 0, isFromCache: false))]),
                router: SpyReviewListRouter()
            )
            weakPresenter = presenter
        }

        #expect(weakPresenter == nil)
    }
}
