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
    private var refreshTask: Task<Void, Never>?
    private(set) var state: MovieListViewState = .idle
    private var hasLoaded = false
    private var isFromCache = false
    private var refreshErrorMessage: String?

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
        guard refreshTask == nil else { return }
        let task = Task { [weak self] in
            guard let self else { return }
            await self.performRefresh()
        }
        refreshTask = task
        await task.value
        refreshTask = nil
    }

    private func performRefresh() async {
        nextPageTask?.cancel()
        nextPageTask = nil
        await loadFirstPage(forceRefresh: true, showLoading: false)
    }

    func rowAppeared(_ id: Int) {
        guard refreshTask == nil else { return }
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
            await self.fetchNextPage()
            self.nextPageTask = nil
        }
    }

    private func loadFirstPage(forceRefresh: Bool, showLoading: Bool) async {
        let previousItems = tracker.items
        let previousCache = isFromCache

        if showLoading || previousItems.isEmpty {
            state = .loading
        } else {
            state = .refreshing(movies: previousItems, isFromCache: previousCache)
        }

        do {
            let result = try await interactor.movies(
                genreID: genreID,
                page: 1,
                forceRefresh: forceRefresh
            )
            tracker.reset()
            // begin() only fails when loading/finished; reset() clears both.
            guard tracker.begin() else {
                assertionFailure("Fresh tracker must accept begin()")
                return
            }
            tracker.finish(result)
            isFromCache = result.isFromCache
            hasLoaded = true
            refreshErrorMessage = nil
            syncState()
        } catch {
            if PresentationErrorMessage.isCancellation(error) {
                if previousItems.isEmpty {
                    tracker.reset()
                    state = .idle
                } else {
                    refreshErrorMessage = nil
                    state = .content(
                        movies: previousItems,
                        footer: tracker.footer,
                        isFromCache: previousCache,
                        refreshErrorMessage: nil
                    )
                }
                return
            }

            if previousItems.isEmpty {
                tracker.reset()
                state = .error(message: PresentationErrorMessage.message(for: error))
            } else {
                refreshErrorMessage = PresentationErrorMessage.message(for: error)
                state = .content(
                    movies: previousItems,
                    footer: tracker.footer,
                    isFromCache: previousCache,
                    refreshErrorMessage: refreshErrorMessage
                )
            }
        }
    }

    private func fetchNextPage() async {
        let page = tracker.nextPage

        do {
            let result = try await interactor.movies(
                genreID: genreID,
                page: page,
                forceRefresh: false
            )
            tracker.finish(result)
            isFromCache = result.isFromCache
            hasLoaded = true
            refreshErrorMessage = nil
            syncState()
        } catch {
            if PresentationErrorMessage.isCancellation(error) {
                tracker.cancelLoad()
                syncState()
                return
            }

            tracker.fail()
            syncState()
        }
    }

    private func syncState() {
        if tracker.items.isEmpty {
            state = .empty(isFromCache: isFromCache)
        } else {
            state = .content(
                movies: tracker.items,
                footer: tracker.footer,
                isFromCache: isFromCache,
                refreshErrorMessage: refreshErrorMessage
            )
        }
    }
}
