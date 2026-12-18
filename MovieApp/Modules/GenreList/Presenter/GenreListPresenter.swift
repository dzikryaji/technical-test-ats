import Foundation
import Observation

@MainActor
@Observable
final class GenreListPresenter {
    private let interactor: GenreListInteractorProtocol
    private let router: GenreListRouterProtocol
    private var refreshTask: Task<Void, Never>?
    private(set) var state: GenreListViewState = .idle
    private var hasLoaded = false
    private var refreshErrorMessage: String?

    init(interactor: GenreListInteractorProtocol, router: GenreListRouterProtocol) {
        self.interactor = interactor
        self.router = router
    }

    func loadIfNeeded() async {
        guard !hasLoaded else { return }
        await load()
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
        switch state {
        case let .content(genres, isFromCache, _), let .refreshing(genres, isFromCache):
            state = .refreshing(genres: genres, isFromCache: isFromCache)
            await load(showLoading: false, previousGenres: genres, previousCache: isFromCache)
        case let .empty(isFromCache):
            state = .refreshing(genres: [], isFromCache: isFromCache)
            await load(showLoading: false, previousGenres: [], previousCache: isFromCache)
        default:
            state = .loading
            await load(showLoading: false, previousGenres: [], previousCache: false)
        }
    }

    func retry() async {
        await load()
    }

    func select(_ genre: Genre) {
        router.showMovieList(genreID: genre.id, genreName: genre.name)
    }

    private func load(showLoading: Bool = true) async {
        await load(showLoading: showLoading, previousGenres: [], previousCache: false)
    }

    private func load(showLoading: Bool, previousGenres: [Genre], previousCache: Bool) async {
        if showLoading {
            state = .loading
        }

        do {
            let loaded = try await interactor.fetchGenres()
            hasLoaded = true

            refreshErrorMessage = nil
            if loaded.value.isEmpty {
                state = .empty(isFromCache: loaded.isFromCache)
            } else {
                state = .content(genres: loaded.value, isFromCache: loaded.isFromCache)
            }
        } catch {
            if PresentationErrorMessage.isCancellation(error) {
                if !previousGenres.isEmpty {
                    state = .content(genres: previousGenres, isFromCache: previousCache, refreshErrorMessage: nil)
                } else if case let .refreshing(genres, isFromCache) = state, !genres.isEmpty {
                    state = .content(genres: genres, isFromCache: isFromCache, refreshErrorMessage: nil)
                } else {
                    hasLoaded = false
                    state = .idle
                }
                return
            }

            if !previousGenres.isEmpty {
                refreshErrorMessage = PresentationErrorMessage.message(for: error)
                state = .content(
                    genres: previousGenres,
                    isFromCache: previousCache,
                    refreshErrorMessage: refreshErrorMessage
                )
            } else {
                state = .error(message: PresentationErrorMessage.message(for: error))
            }
        }
    }
}
