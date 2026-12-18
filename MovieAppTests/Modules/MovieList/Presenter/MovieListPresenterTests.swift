import Foundation
import Testing
@testable import MovieApp

@MainActor
struct MovieListPresenterTests {
    private let first = Movie(
        id: 1,
        title: "First",
        posterPath: nil,
        releaseDate: "2020-01-01",
        voteAverage: 7,
        overview: ""
    )
    private let second = Movie(
        id: 2,
        title: "Second",
        posterPath: nil,
        releaseDate: "2020-01-02",
        voteAverage: 8,
        overview: ""
    )
    private let third = Movie(
        id: 3,
        title: "Third",
        posterPath: nil,
        releaseDate: "2020-01-03",
        voteAverage: 9,
        overview: ""
    )

    @Test
    func loadsFirstPageAndShowsContent() async {
        let interactor = MockMovieListInteractor(results: [
            .success(Page(items: [first, second], page: 1, totalPages: 2, isFromCache: false)),
        ])
        let presenter = makePresenter(interactor: interactor)

        #expect(presenter.state == .idle)
        await presenter.loadIfNeeded()
        await presenter.loadIfNeeded()

        #expect(
            presenter.state == .content(
                movies: [first, second],
                footer: .none,
                isFromCache: false
            )
        )
        #expect(await interactor.callCount() == 1)
    }

    @Test
    func appendsNextPageAndStopsAtLastPage() async {
        let interactor = MockMovieListInteractor(results: [
            .success(Page(items: [first], page: 1, totalPages: 2, isFromCache: false)),
            .success(Page(items: [second], page: 2, totalPages: 2, isFromCache: false)),
        ])
        let presenter = makePresenter(interactor: interactor)

        await presenter.loadIfNeeded()
        await presenter.loadNextPageIfNeeded()

        #expect(
            presenter.state == .content(
                movies: [first, second],
                footer: .end,
                isFromCache: false
            )
        )

        await presenter.loadNextPageIfNeeded()
        #expect(await interactor.callCount() == 2)
    }

    @Test
    func failedNextPageKeepsFirstPageAndOffersRetry() async {
        let interactor = MockMovieListInteractor(results: [
            .success(Page(items: [first], page: 1, totalPages: 2, isFromCache: false)),
            .failure(NetworkError.serverError),
        ])
        let presenter = makePresenter(interactor: interactor)

        await presenter.loadIfNeeded()
        await presenter.loadNextPageIfNeeded()

        #expect(
            presenter.state == .content(
                movies: [first],
                footer: .retry,
                isFromCache: false
            )
        )

        await presenter.retry()
        #expect(await interactor.callCount() == 3)
    }

    @Test
    func duplicateMoviesAcrossPagesAreIgnored() async {
        let interactor = MockMovieListInteractor(results: [
            .success(Page(items: [first], page: 1, totalPages: 2, isFromCache: false)),
            .success(Page(items: [first, second], page: 2, totalPages: 2, isFromCache: false)),
        ])
        let presenter = makePresenter(interactor: interactor)

        await presenter.loadIfNeeded()
        await presenter.loadNextPageIfNeeded()

        #expect(
            presenter.state == .content(
                movies: [first, second],
                footer: .end,
                isFromCache: false
            )
        )
    }

    @Test
    func emptyGenreShowsEmptyState() async {
        let interactor = MockMovieListInteractor(results: [
            .success(Page(items: [], page: 1, totalPages: 0, isFromCache: false)),
        ])
        let presenter = makePresenter(interactor: interactor)

        await presenter.loadIfNeeded()

        #expect(presenter.state == .empty(isFromCache: false))
    }

    @Test
    func flagsContentThatComesFromCache() async {
        let interactor = MockMovieListInteractor(results: [
            .success(Page(items: [first], page: 1, totalPages: 1, isFromCache: true)),
        ])
        let presenter = makePresenter(interactor: interactor)

        await presenter.loadIfNeeded()

        #expect(
            presenter.state == .content(
                movies: [first],
                footer: .end,
                isFromCache: true
            )
        )
    }

    @Test
    func firstPageFailureShowsErrorAndRetryRecovers() async {
        let interactor = MockMovieListInteractor(results: [
            .failure(NetworkError.notConnected),
            .success(Page(items: [first], page: 1, totalPages: 1, isFromCache: false)),
        ])
        let presenter = makePresenter(interactor: interactor)

        await presenter.loadIfNeeded()
        #expect(
            presenter.state == .error(
                message: "No internet connection. Check your connection and try again."
            )
        )

        await presenter.retry()
        #expect(
            presenter.state == .content(
                movies: [first],
                footer: .end,
                isFromCache: false
            )
        )
    }

    @Test
    func cancelledFirstLoadCanRetry() async {
        let interactor = MockMovieListInteractor(results: [
            .failure(CancellationError()),
            .success(Page(items: [first], page: 1, totalPages: 1, isFromCache: false)),
        ])
        let presenter = makePresenter(interactor: interactor)

        await presenter.loadIfNeeded()
        #expect(presenter.state == .idle)

        await presenter.loadIfNeeded()
        #expect(await interactor.callCount() == 2)
    }

    @Test
    func refreshRequestsFreshPagesAndKeepsContentVisible() async {
        let interactor = RecordingMovieListInteractor(
            result: Page(items: [first], page: 1, totalPages: 1, isFromCache: false)
        )
        let presenter = makePresenter(interactor: interactor)
        await interactor.setPresenter(presenter)

        await presenter.loadIfNeeded()
        await presenter.refresh()

        let observed = await interactor.observedState
        let forced = await interactor.lastForceRefresh
        #expect(observed == .refreshing(movies: [first], isFromCache: false))
        #expect(forced == true)
        #expect(
            presenter.state == .content(
                movies: [first],
                footer: .end,
                isFromCache: false
            )
        )
    }

    @Test
    func rowAppearedNearEndLoadsNextPageOnce() async {
        let movies = (1...10).map {
            Movie(id: $0, title: "\($0)", posterPath: nil, releaseDate: "2020-01-01", voteAverage: 7, overview: "")
        }
        let interactor = MockMovieListInteractor(results: [
            .success(Page(items: movies, page: 1, totalPages: 2, isFromCache: false)),
            .success(Page(items: [Movie(id: 11, title: "11", posterPath: nil, releaseDate: "2020-01-01", voteAverage: 7, overview: "")], page: 2, totalPages: 2, isFromCache: false)),
        ])
        let presenter = makePresenter(interactor: interactor)
        await presenter.loadIfNeeded()

        presenter.rowAppeared(1)
        presenter.rowAppeared(10)
        await presenter.loadNextPageIfNeeded()

        #expect(await interactor.callCount() == 2)
        if case let .content(items, footer, _, _) = presenter.state {
            #expect(items.count == 11)
            #expect(footer == .end)
        } else {
            #expect(Bool(false))
        }
    }

    @Test
    func cancelledLoadDoesNotShowRetryAndCanLoadAgain() async {
        let movies = (1...10).map {
            Movie(id: $0, title: "\($0)", posterPath: nil, releaseDate: "2020-01-01", voteAverage: 7, overview: "")
        }
        let interactor = MockMovieListInteractor(results: [
            .success(Page(items: movies, page: 1, totalPages: 2, isFromCache: false)),
            .failure(CancellationError()),
            .success(Page(items: [Movie(id: 11, title: "11", posterPath: nil, releaseDate: "2020-01-01", voteAverage: 7, overview: "")], page: 2, totalPages: 2, isFromCache: false)),
        ])
        let presenter = makePresenter(interactor: interactor)
        await presenter.loadIfNeeded()
        await presenter.loadNextPageIfNeeded()

        if case let .content(items, footer, _, _) = presenter.state {
            #expect(items.count == 10)
            #expect(footer == .none)
        } else {
            #expect(Bool(false))
        }

        presenter.rowAppeared(10)
        await presenter.loadNextPageIfNeeded()

        if case let .content(items, footer, _, _) = presenter.state {
            #expect(items.count == 11)
            #expect(footer == .end)
        } else {
            #expect(Bool(false))
        }
    }

    @Test
    func realFailureBlocksAutoLoadUntilRetry() async {
        let movies = (1...10).map {
            Movie(id: $0, title: "\($0)", posterPath: nil, releaseDate: "2020-01-01", voteAverage: 7, overview: "")
        }
        let interactor = MockMovieListInteractor(results: [
            .success(Page(items: movies, page: 1, totalPages: 2, isFromCache: false)),
            .failure(NetworkError.serverError),
            .success(Page(items: [Movie(id: 11, title: "11", posterPath: nil, releaseDate: "2020-01-01", voteAverage: 7, overview: "")], page: 2, totalPages: 2, isFromCache: false)),
        ])
        let presenter = makePresenter(interactor: interactor)
        await presenter.loadIfNeeded()
        await presenter.loadNextPageIfNeeded()

        let callsAfterFailure = await interactor.callCount()
        presenter.rowAppeared(10)
        #expect(await interactor.callCount() == callsAfterFailure)

        await presenter.retry()
        #expect(await interactor.callCount() == callsAfterFailure + 1)
    }

    @Test
    func refreshFailureKeepsExistingContent() async {
        let interactor = MockMovieListInteractor(results: [
            .success(Page(items: [first], page: 1, totalPages: 1, isFromCache: false)),
            .failure(NetworkError.serverError),
        ])
        let presenter = makePresenter(interactor: interactor)

        await presenter.loadIfNeeded()
        await presenter.refresh()

        #expect(
            presenter.state == .content(
                movies: [first],
                footer: .end,
                isFromCache: false,
                refreshErrorMessage: "The server is unavailable. Please try again later."
            )
        )
        #expect(await interactor.callCount() == 2)
    }

    @Test
    func cancelledRefreshLeavesNoError() async {
        let interactor = MockMovieListInteractor(results: [
            .success(Page(items: [first], page: 1, totalPages: 1, isFromCache: false)),
            .failure(CancellationError()),
        ])
        let presenter = makePresenter(interactor: interactor)

        await presenter.loadIfNeeded()
        await presenter.refresh()

        #expect(
            presenter.state == .content(
                movies: [first],
                footer: .end,
                isFromCache: false,
                refreshErrorMessage: nil
            )
        )
    }

    @Test
    func secondRefreshDuringRunningRefreshMakesNoExtraCall() async {
        let interactor = RecordingMovieListInteractor(
            result: Page(items: [first], page: 1, totalPages: 1, isFromCache: false),
            reenterRefresh: true
        )
        let presenter = makePresenter(interactor: interactor)
        await interactor.setPresenter(presenter)

        await presenter.loadIfNeeded()
        await presenter.refresh()

        #expect(await interactor.callCount == 2)
        #expect(
            presenter.state == .content(
                movies: [first],
                footer: .end,
                isFromCache: false
            )
        )
    }

    @Test
    func selectingMoviePushesDetailRoute() async {
        let router = SpyMovieListRouter()
        let interactor = MockMovieListInteractor(results: [
            .success(Page(items: [first], page: 1, totalPages: 1, isFromCache: false)),
        ])
        let presenter = MovieListPresenter(
            genreID: 28,
            genreName: "Action",
            interactor: interactor,
            router: router
        )

        presenter.select(third)

        #expect(router.shownMovieIDs == [3])
    }

    private func makePresenter(interactor: MovieListInteractorProtocol) -> MovieListPresenter {
        MovieListPresenter(
            genreID: 28,
            genreName: "Action",
            interactor: interactor,
            router: SpyMovieListRouter()
        )
    }
}

private actor RecordingMovieListInteractor: MovieListInteractorProtocol {
    private let resultBox: LockedBox<Page<Movie>>
    private let presenterBox = LockedBox<MovieListPresenter?>(nil)
    private let observedBox = LockedBox<MovieListViewState?>(nil)
    private let forceBox = LockedBox<Bool?>(nil)
    private var count = 0
    private let reenterRefresh: Bool

    init(result: Page<Movie>, reenterRefresh: Bool = false) {
        resultBox = LockedBox(result)
        self.reenterRefresh = reenterRefresh
    }

    func setPresenter(_ presenter: MovieListPresenter) {
        presenterBox.value = presenter
    }

    var observedState: MovieListViewState? {
        observedBox.value
    }

    var lastForceRefresh: Bool? {
        forceBox.value
    }

    var callCount: Int { count }

    func movies(genreID: Int, page: Int, forceRefresh: Bool) async throws -> Page<Movie> {
        count += 1
        forceBox.value = forceRefresh
        if count == 2 {
            observedBox.value = await MainActor.run { presenterBox.value?.state }
            if reenterRefresh, let presenter = presenterBox.value {
                await presenter.refresh()
            }
        }
        return resultBox.value
    }
}
