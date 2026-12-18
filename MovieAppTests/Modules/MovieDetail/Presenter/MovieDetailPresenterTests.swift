import Foundation
import Testing
@testable import MovieApp

@MainActor
struct MovieDetailPresenterTests {
    private let detail = MovieDetail(
        id: 76341,
        title: "Mad Max: Fury Road",
        posterPath: nil,
        backdropPath: nil,
        tagline: "What a lovely day.",
        voteAverage: 7.9,
        releaseDate: "2015-05-15",
        runtime: 120,
        genres: [Genre(id: 28, name: "Action")],
        overview: "An apocalyptic story of survival."
    )

    @Test
    func loadsDetailAndFormatsMetadata() async {
        let interactor = MockMovieDetailInteractor(results: [
            .success(Loaded(value: detail, isFromCache: false)),
        ])
        let presenter = makePresenter(interactor: interactor)

        #expect(presenter.state == .idle)
        #expect(presenter.title == "")

        await presenter.loadIfNeeded()
        await presenter.loadIfNeeded()

        #expect(
            presenter.state == .content(
                detail: detail,
                year: "2015",
                runtime: "2h",
                isFromCache: false,
                trailer: nil
            )
        )
        #expect(presenter.title == "Mad Max: Fury Road")
        #expect(await interactor.callCount() == 1)
    }

    @Test
    func titleMatchesContentAcrossCacheNetworkAndErrorStates() async {
        let cached = Loaded(value: detail, isFromCache: true)
        let network = Loaded(value: detail, isFromCache: false)
        let interactor = MockMovieDetailInteractor(results: [
            .success(cached),
            .failure(NetworkError.serverError),
            .success(network),
        ])
        let presenter = makePresenter(interactor: interactor)

        #expect(presenter.title == "")
        await presenter.loadIfNeeded()
        #expect(presenter.title == "Mad Max: Fury Road")
        await presenter.retry()
        #expect(presenter.title == "")
        await presenter.retry()
        #expect(presenter.title == "Mad Max: Fury Road")
    }

    @Test
    func handlesMissingOptionalMetadata() async {
        let sparse = MovieDetail(
            id: 7,
            title: "Sparse",
            posterPath: nil,
            backdropPath: nil,
            tagline: "",
            voteAverage: 0,
            releaseDate: "",
            runtime: nil,
            genres: [],
            overview: ""
        )
        let interactor = MockMovieDetailInteractor(results: [
            .success(Loaded(value: sparse, isFromCache: true)),
        ])
        let presenter = makePresenter(interactor: interactor)

        await presenter.loadIfNeeded()

        #expect(
            presenter.state == .content(
                detail: sparse,
                year: "Unknown year",
                runtime: "Runtime unavailable",
                isFromCache: true,
                trailer: nil
            )
        )
    }

    @Test
    func titleIsEmptyWhileLoading() async {
        let presenterBox = LockedBox<MovieDetailPresenter?>(nil)
        let observed = LockedBox<String?>(nil)
        let interactor = CallbackMovieDetailInteractor(
            result: Loaded(value: detail, isFromCache: false),
            onDetail: { @MainActor in
                guard let presenter = presenterBox.value else { return }
                observed.value = presenter.title
            }
        )
        let presenter = makePresenter(interactor: interactor)
        presenterBox.value = presenter

        #expect(presenter.title == "")
        await presenter.loadIfNeeded()

        #expect(observed.value == "")
        #expect(presenter.state == .content(detail: detail, year: "2015", runtime: "2h", isFromCache: false, trailer: nil))
        #expect(presenter.title == "Mad Max: Fury Road")
    }

    @Test
    func titleIsEmptyInErrorState() async {
        let interactor = MockMovieDetailInteractor(results: [
            .failure(NetworkError.serverError),
        ])
        let presenter = makePresenter(interactor: interactor)

        await presenter.loadIfNeeded()

        #expect(presenter.state == .error(message: "The server is unavailable. Please try again later."))
        #expect(presenter.title == "")
    }

    @Test
    func failureShowsErrorAndRetryRecovers() async {
        let interactor = MockMovieDetailInteractor(results: [
            .failure(NetworkError.serverError),
            .success(Loaded(value: detail, isFromCache: false)),
        ])
        let presenter = makePresenter(interactor: interactor)

        await presenter.loadIfNeeded()
        #expect(
            presenter.state == .error(message: "The server is unavailable. Please try again later.")
        )

        await presenter.retry()
        #expect(
            presenter.state == .content(
                detail: detail,
                year: "2015",
                runtime: "2h",
                isFromCache: false,
                trailer: nil
            )
        )
        #expect(await interactor.callCount() == 2)
    }

    @Test
    func cancellationKeepsIdleStateUntilNextLoad() async {
        let interactor = MockMovieDetailInteractor(results: [
            .failure(CancellationError()),
            .success(Loaded(value: detail, isFromCache: false)),
        ])
        let presenter = makePresenter(interactor: interactor)

        await presenter.loadIfNeeded()
        #expect(presenter.state == .idle)

        await presenter.loadIfNeeded()
        #expect(await interactor.callCount() == 2)
    }

    @Test
    func showsTrailerWhenAvailable() async {
        let trailer = Video(id: "v1", name: "Official Trailer", key: "abc123", site: "YouTube", type: "Trailer", official: true)
        let interactor = MockMovieDetailInteractor(
            results: [.success(Loaded(value: detail, isFromCache: false))],
            trailerResults: [.success(Loaded(value: trailer, isFromCache: false))]
        )
        let presenter = makePresenter(interactor: interactor)

        await presenter.loadIfNeeded()

        #expect(
            presenter.state == .content(
                detail: detail,
                year: "2015",
                runtime: "2h",
                isFromCache: false,
                trailer: TrailerSheetItem(id: "v1", name: "Official Trailer", key: "abc123")
            )
        )
    }

    @Test
    func routesToReviewsAndTrailerFromPresenterState() async {
        let trailer = TrailerSheetItem(id: "v1", name: "Official Trailer", key: "abc123")
        let interactor = MockMovieDetailInteractor(
            results: [.success(Loaded(value: detail, isFromCache: false))],
            trailerResults: [.success(Loaded(value: Video(id: "v1", name: "Official Trailer", key: "abc123", site: "YouTube", type: "Trailer", official: true), isFromCache: false))]
        )
        let router = SpyMovieDetailRouter()
        let presenter = MovieDetailPresenter(movieID: detail.id, interactor: interactor, router: router)

        presenter.showReviews()
        presenter.playTrailer()
        #expect(router.shownReviewMovieIDs == [detail.id])
        #expect(router.shownTrailers.isEmpty)

        await presenter.loadIfNeeded()
        presenter.playTrailer()
        #expect(router.shownTrailers == [trailer])
    }

    @Test
    func detailLoadsWhenTrailerRequestFails() async {
        let interactor = MockMovieDetailInteractor(
            results: [.success(Loaded(value: detail, isFromCache: false))],
            trailerResults: [.failure(NetworkError.serverError)]
        )
        let presenter = makePresenter(interactor: interactor)

        await presenter.loadIfNeeded()

        #expect(
            presenter.state == .content(
                detail: detail,
                year: "2015",
                runtime: "2h",
                isFromCache: false,
                trailer: nil
            )
        )
    }

    private func makePresenter(interactor: MovieDetailInteractorProtocol) -> MovieDetailPresenter {
        MovieDetailPresenter(
            movieID: 76341,
            interactor: interactor,
            router: SpyMovieDetailRouter()
        )
    }
}

private actor CallbackMovieDetailInteractor: MovieDetailInteractorProtocol {
    let result: Loaded<MovieDetail>
    private let onDetail: @MainActor @Sendable () -> Void

    init(result: Loaded<MovieDetail>, onDetail: @escaping @MainActor @Sendable () -> Void) {
        self.result = result
        self.onDetail = onDetail
    }

    func detail(id: Int) async throws -> Loaded<MovieDetail> {
        await onDetail()
        return result
    }

    func trailer(movieID: Int) async throws -> Loaded<Video?> {
        Loaded(value: nil, isFromCache: false)
    }
}
