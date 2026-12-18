import Foundation
import Testing
@testable import MovieApp

@MainActor
struct GenreListPresenterTests {
    private let genres = [Genre(id: 28, name: "Action"), Genre(id: 35, name: "Comedy")]

    @Test
    func startsIdleAndLoadsContent() async {
        let interactor = MockInteractor(result: .success(Loaded(value: genres, isFromCache: false)))
        let router = SpyRouter()
        let presenter = GenreListPresenter(interactor: interactor, router: router)

        #expect(presenter.state == .idle)

        await presenter.loadIfNeeded()

        #expect(presenter.state == .content(genres: genres, isFromCache: false))
    }

    @Test
    func showsEmptyStateForEmptyGenres() async {
        let interactor = MockInteractor(result: .success(Loaded(value: [], isFromCache: false)))
        let presenter = GenreListPresenter(interactor: interactor, router: SpyRouter())

        await presenter.loadIfNeeded()

        #expect(presenter.state == .empty(isFromCache: false))
    }

    @Test
    func showsUnauthorizedMessage() async {
        let interactor = MockInteractor(result: .failure(NetworkError.unauthorized))
        let presenter = GenreListPresenter(interactor: interactor, router: SpyRouter())

        await presenter.loadIfNeeded()

        #expect(presenter.state == .error(message: "Your TMDB token is not authorized."))
    }

    @Test
    func flagsContentThatComesFromCache() async {
        let interactor = MockInteractor(result: .success(Loaded(value: genres, isFromCache: true)))
        let presenter = GenreListPresenter(interactor: interactor, router: SpyRouter())

        await presenter.loadIfNeeded()

        #expect(presenter.state == .content(genres: genres, isFromCache: true))
    }

    @Test
    func showsOfflineMessageWhenCacheIsEmpty() async {
        let interactor = MockInteractor(result: .failure(NetworkError.notConnected))
        let presenter = GenreListPresenter(interactor: interactor, router: SpyRouter())

        await presenter.loadIfNeeded()

        #expect(
            presenter.state == .error(
                message: "No internet connection. Check your connection and try again."
            )
        )
    }

    @Test
    func retryRecoversAfterFailure() async {
        let interactor = MockInteractor(results: [
            .failure(NetworkError.serverError),
            .success(Loaded(value: genres, isFromCache: false)),
        ])
        let presenter = GenreListPresenter(interactor: interactor, router: SpyRouter())

        await presenter.loadIfNeeded()
        #expect(presenter.state == .error(message: "The server is unavailable. Please try again later."))

        await presenter.retry()

        #expect(presenter.state == .content(genres: genres, isFromCache: false))
        #expect(await interactor.fetchCount() == 2)
    }

    @Test
    func cancelledFirstLoadIsRetriedOnReentry() async {
        let interactor = MockInteractor(results: [
            .failure(NetworkError.cancelled),
            .success(Loaded(value: genres, isFromCache: false)),
        ])
        let presenter = GenreListPresenter(interactor: interactor, router: SpyRouter())

        await presenter.loadIfNeeded()
        #expect(presenter.state == .idle)

        await presenter.loadIfNeeded()
        #expect(presenter.state == .content(genres: genres, isFromCache: false))
        #expect(await interactor.fetchCount() == 2)
    }

    @Test
    func secondTaskDoesNotRefetchAfterSuccess() async {
        let interactor = MockInteractor(result: .success(Loaded(value: genres, isFromCache: false)))
        let presenter = GenreListPresenter(interactor: interactor, router: SpyRouter())

        await presenter.loadIfNeeded()
        await presenter.loadIfNeeded()

        #expect(await interactor.fetchCount() == 1)
    }

    @Test
    func refreshAlwaysFetchesAgain() async {
        let interactor = MockInteractor(result: .success(Loaded(value: genres, isFromCache: false)))
        let presenter = GenreListPresenter(interactor: interactor, router: SpyRouter())

        await presenter.loadIfNeeded()
        await presenter.refresh()

        #expect(await interactor.fetchCount() == 2)
    }

    @Test
    func refreshKeepsContentVisible() async {
        let interactor = RecordingInteractor(result: .success(Loaded(value: genres, isFromCache: false)))
        let presenter = GenreListPresenter(interactor: interactor, router: SpyRouter())
        interactor.presenter = presenter

        await presenter.loadIfNeeded()
        await presenter.refresh()

        #expect(interactor.observedState == .refreshing(genres: genres, isFromCache: false))
        #expect(presenter.state == .content(genres: genres, isFromCache: false))
    }

    @Test
    func selectingGenrePushesMovieListRoute() {
        let interactor = MockInteractor(result: .success(Loaded(value: genres, isFromCache: false)))
        let router = SpyRouter()
        let presenter = GenreListPresenter(interactor: interactor, router: router)

        presenter.select(genres[0])

        #expect(router.shownRoutes.count == 1)
        #expect(router.shownRoutes.first?.genreID == 28)
        #expect(router.shownRoutes.first?.genreName == "Action")
    }

    @Test
    func refreshFailureKeepsExistingContent() async {
        let genres = [Genre(id: 28, name: "Action")]
        let interactor = MockInteractor(results: [
            .success(Loaded(value: genres, isFromCache: false)),
            .failure(NetworkError.serverError),
        ])
        let presenter = GenreListPresenter(interactor: interactor, router: SpyRouter())

        await presenter.loadIfNeeded()
        await presenter.refresh()

        #expect(presenter.state == .content(genres: genres, isFromCache: false, refreshErrorMessage: "The server is unavailable. Please try again later."))
    }

    @Test
    func refreshMakesOneRequestAndKeepsContentVisible() async {
        let genres = [Genre(id: 28, name: "Action")]
        let interactor = RecordingInteractor(result: .success(Loaded(value: genres, isFromCache: false)))
        let presenter = GenreListPresenter(interactor: interactor, router: SpyRouter())
        interactor.presenter = presenter

        await presenter.loadIfNeeded()
        await presenter.refresh()

        #expect(interactor.callCount == 2)
        #expect(interactor.observedState == .refreshing(genres: genres, isFromCache: false))
        #expect(presenter.state == .content(genres: genres, isFromCache: false))
    }

    @Test
    func cancelledRefreshLeavesNoError() async {
        let genres = [Genre(id: 28, name: "Action")]
        let interactor = MockInteractor(results: [
            .success(Loaded(value: genres, isFromCache: false)),
            .failure(CancellationError()),
        ])
        let presenter = GenreListPresenter(interactor: interactor, router: SpyRouter())

        await presenter.loadIfNeeded()
        await presenter.refresh()

        #expect(presenter.state == .content(genres: genres, isFromCache: false, refreshErrorMessage: nil))
    }
}

private final class RecordingInteractor: GenreListInteractorProtocol {
    private let resultBox: LockedBox<Result<Loaded<[Genre]>, Error>?>
    private let countBox = LockedBox(0)
    private let presenterBox = LockedBox<GenreListPresenter?>(nil)
    private let observedBox = LockedBox<GenreListViewState?>(nil)

    init(result: Result<Loaded<[Genre]>, Error>) {
        resultBox = LockedBox(result)
    }

    var presenter: GenreListPresenter? {
        get { presenterBox.value }
        set { presenterBox.value = newValue }
    }

    var observedState: GenreListViewState? {
        observedBox.value
    }

    var callCount: Int {
        countBox.value
    }

    func fetchGenres() async throws -> Loaded<[Genre]> {
        let count = countBox.value + 1
        countBox.value = count

        if count == 2 {
            observedBox.value = await MainActor.run { presenterBox.value?.state }
            if let presenter = presenterBox.value {
                await presenter.refresh()
            }
        }

        guard let result = resultBox.value else {
            throw NetworkError.decodingFailed
        }
        return try result.get()
    }
}
