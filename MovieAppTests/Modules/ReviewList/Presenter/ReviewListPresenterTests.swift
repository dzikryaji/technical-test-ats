import Foundation
import Testing
@testable import MovieApp

@MainActor
struct ReviewListPresenterTests {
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
        avatarURL: nil,
        createdAt: "2018-07-05T13:22:41.754Z"
    )

    @Test
    func loadsFirstPage() async {
        let interactor = MockReviewListInteractor(results: [
            .success(Page(items: [first], page: 1, totalPages: 2, isFromCache: false)),
        ])
        let presenter = ReviewListPresenter(movieID: 76341, interactor: interactor, router: SpyReviewListRouter())

        await presenter.loadIfNeeded()
        await presenter.loadIfNeeded()

        #expect(
            presenter.state == .content(
                reviews: [first],
                footer: .none,
                isFromCache: false
            )
        )
        #expect(await interactor.callCount() == 1)
    }

    @Test
    func appendsNextPageAndStopsAtEnd() async {
        let interactor = MockReviewListInteractor(results: [
            .success(Page(items: [first], page: 1, totalPages: 2, isFromCache: false)),
            .success(Page(items: [second], page: 2, totalPages: 2, isFromCache: false)),
        ])
        let presenter = ReviewListPresenter(movieID: 76341, interactor: interactor, router: SpyReviewListRouter())

        await presenter.loadIfNeeded()
        await presenter.loadNextPageIfNeeded()
        await presenter.loadNextPageIfNeeded()

        #expect(
            presenter.state == .content(
                reviews: [first, second],
                footer: .end,
                isFromCache: false
            )
        )
        #expect(await interactor.callCount() == 2)
    }

    @Test
    func emptyReviewsShowsEmptyState() async {
        let interactor = MockReviewListInteractor(results: [
            .success(Page(items: [], page: 1, totalPages: 0, isFromCache: false)),
        ])
        let presenter = ReviewListPresenter(movieID: 76341, interactor: interactor, router: SpyReviewListRouter())

        await presenter.loadIfNeeded()

        #expect(presenter.state == .empty(isFromCache: false))
    }

    @Test
    func pageErrorShowsRetryAndRecovers() async {
        let interactor = MockReviewListInteractor(results: [
            .success(Page(items: [first], page: 1, totalPages: 2, isFromCache: false)),
            .failure(NetworkError.serverError),
            .success(Page(items: [second], page: 2, totalPages: 2, isFromCache: false)),
        ])
        let presenter = ReviewListPresenter(movieID: 76341, interactor: interactor, router: SpyReviewListRouter())

        await presenter.loadIfNeeded()
        await presenter.loadNextPageIfNeeded()

        #expect(
            presenter.state == .content(
                reviews: [first],
                footer: .retry,
                isFromCache: false
            )
        )

        await presenter.retry()
        #expect(
            presenter.state == .content(
                reviews: [first, second],
                footer: .end,
                isFromCache: false
            )
        )
    }

    @Test
    func firstPageFailureShowsError() async {
        let interactor = MockReviewListInteractor(results: [
            .failure(NetworkError.notConnected),
        ])
        let presenter = ReviewListPresenter(movieID: 76341, interactor: interactor, router: SpyReviewListRouter())

        await presenter.loadIfNeeded()

        #expect(
            presenter.state == .error(
                message: "No internet connection. Check your connection and try again."
            )
        )
    }

    @Test
    func cachedReviewsShowOfflineFlag() async {
        let interactor = MockReviewListInteractor(results: [
            .success(Page(items: [first], page: 1, totalPages: 1, isFromCache: true)),
        ])
        let presenter = ReviewListPresenter(movieID: 76341, interactor: interactor, router: SpyReviewListRouter())

        await presenter.loadIfNeeded()

        #expect(presenter.state == .content(reviews: [first], footer: .end, isFromCache: true))
    }

    @Test
    func cancellationKeepsIdleState() async {
        let interactor = MockReviewListInteractor(results: [
            .failure(CancellationError()),
        ])
        let presenter = ReviewListPresenter(movieID: 76341, interactor: interactor, router: SpyReviewListRouter())

        await presenter.loadIfNeeded()

        #expect(presenter.state == .idle)
    }

    @Test
    func rowAppearedLoadsNextPageAndCancelledLoadCanRecover() async {
        let reviews = (1...10).map {
            Review(id: "\($0)", author: "A\($0)", content: "C\($0)", avatarURL: nil, createdAt: "2020-01-01")
        }
        let page2 = Review(id: "11", author: "A11", content: "C11", avatarURL: nil, createdAt: "2020-01-02")
        let interactor = MockReviewListInteractor(results: [
            .success(Page(items: reviews, page: 1, totalPages: 2, isFromCache: false)),
            .failure(CancellationError()),
            .success(Page(items: [page2], page: 2, totalPages: 2, isFromCache: false)),
        ])
        let presenter = ReviewListPresenter(movieID: 76341, interactor: interactor, router: SpyReviewListRouter())
        await presenter.loadIfNeeded()
        await presenter.loadNextPageIfNeeded()

        if case let .content(items, footer, _) = presenter.state {
            #expect(items.count == 10)
            #expect(footer == .none)
        } else {
            #expect(Bool(false))
        }

        presenter.rowAppeared("10")
        await presenter.loadNextPageIfNeeded()
        if case let .content(items, footer, _) = presenter.state {
            #expect(items.count == 11)
            #expect(footer == .end)
        } else {
            #expect(Bool(false))
        }
    }
}
