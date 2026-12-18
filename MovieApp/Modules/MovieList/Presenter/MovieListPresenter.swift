import Foundation
import Observation

@MainActor
@Observable
final class MovieListPresenter {
    let genreID: Int
    let genreName: String

    private let interactor: MovieListInteractorProtocol
    private let router: MovieListRouterProtocol
    private var tracker = PaginationTracker<Movie>()
    private var nextPageTask: Task<Void, Never>?
    private(set) var state: MovieListViewState = .idle
    private var hasLoaded = false
    private var isFromCache = false

    init(
        genreID: Int,
        genreName: String,
        interactor: MovieListInteractorProtocol,
        router: MovieListRouterProtocol
    ) {
        self.genreID = genreID
        self.genreName = genreName
        self.interactor = interactor
        self.router = router
    }

    func loadIfNeeded() async {
        guard !hasLoaded else { return }
        await loadFirstPage(forceRefresh: false, showLoading: true)
    }

    func refresh() async {
        nextPageTask?.cancel()
        nextPageTask = nil
        await loadFirstPage(forceRefresh: true, showLoading: false)
    }

    func rowAppeared(_ id: Int) {
        guard tracker.shouldLoadMore(after: id) else { return }
        startNextPageLoad()
    }

    func loadNextPageIfNeeded() async {
        startNextPageLoad()
        await nextPageTask?.value
    }

    func retry() async {
        if tracker.items.isEmpty {
            await loadFirstPage(forceRefresh: false, showLoading: true)
        } else {
            startNextPageLoad()
            await nextPageTask?.value
        }
    }

    func select(_ movie: Movie) {
        router.showMovieDetail(movieID: movie.id)
    }

    private func startNextPageLoad() {
        guard tracker.begin() else { return }
        syncState()
        nextPageTask = Task { [weak self] in
            guard let self else { return }
            await self.fetchPage(forceRefresh: false)
            self.nextPageTask = nil
        }
    }

    private func loadFirstPage(forceRefresh: Bool, showLoading: Bool) async {
        if showLoading || tracker.items.isEmpty {
            state = .loading
        } else {
            state = .refreshing(movies: tracker.items, isFromCache: isFromCache)
        }

        tracker.reset()
        guard tracker.begin() else { return }
        await fetchPage(forceRefresh: forceRefresh)
    }

    private func fetchPage(forceRefresh: Bool) async {
        let page = tracker.nextPage

        do {
            let result = try await interactor.movies(
                genreID: genreID,
                page: page,
                forceRefresh: forceRefresh
            )
            tracker.finish(result)
            isFromCache = result.isFromCache
            hasLoaded = true
            syncState()
        } catch {
            if PresentationErrorMessage.isCancellation(error) {
                tracker.cancelLoad()
                if tracker.items.isEmpty {
                    state = .idle
                } else {
                    syncState()
                }
                return
            }

            tracker.fail()
            if tracker.items.isEmpty {
                state = .error(message: PresentationErrorMessage.message(for: error))
            } else {
                syncState()
            }
        }
    }

    private func syncState() {
        if tracker.items.isEmpty {
            state = .empty(isFromCache: isFromCache)
        } else {
            state = .content(
                movies: tracker.items,
                footer: tracker.footer,
                isFromCache: isFromCache
            )
        }
    }
}
