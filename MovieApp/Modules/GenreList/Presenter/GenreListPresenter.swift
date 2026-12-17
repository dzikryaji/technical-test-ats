import Foundation
import Observation

@MainActor
@Observable
final class GenreListPresenter {
    private let interactor: GenreListInteractorProtocol
    private let router: GenreListRouterProtocol
    private(set) var state: GenreListViewState = .idle
    private var hasLoaded = false

    init(interactor: GenreListInteractorProtocol, router: GenreListRouterProtocol) {
        self.interactor = interactor
        self.router = router
    }

    func loadIfNeeded() async {
        guard !hasLoaded else { return }
        await load()
    }

    func refresh() async {
        switch state {
        case let .content(genres, isFromCache), let .refreshing(genres, isFromCache):
            state = .refreshing(genres: genres, isFromCache: isFromCache)
        case let .empty(isFromCache):
            state = .refreshing(genres: [], isFromCache: isFromCache)
        default:
            state = .loading
        }

        await load(showLoading: false)
    }

    func retry() async {
        await load()
    }

    func select(_ genre: Genre) {
        router.showMovieList(genreID: genre.id, genreName: genre.name)
    }

    private func load(showLoading: Bool = true) async {
        if showLoading {
            state = .loading
        }

        do {
            let loaded = try await interactor.fetchGenres()
            hasLoaded = true

            if loaded.value.isEmpty {
                state = .empty(isFromCache: loaded.isFromCache)
            } else {
                state = .content(genres: loaded.value, isFromCache: loaded.isFromCache)
            }
        } catch {
            if Self.isCancellation(error) {
                hasLoaded = false
                if case let .refreshing(genres, isFromCache) = state {
                    state = genres.isEmpty
                        ? .empty(isFromCache: isFromCache)
                        : .content(genres: genres, isFromCache: isFromCache)
                } else {
                    state = .idle
                }
                return
            }

            state = .error(message: Self.message(for: error))
        }
    }

    private static func isCancellation(_ error: Error) -> Bool {
        if error is CancellationError { return true }
        guard let networkError = error as? NetworkError else { return false }
        return networkError == .cancelled
    }

    private static func message(for error: Error) -> String {
        guard let networkError = error as? NetworkError else {
            return "Something went wrong. Please try again."
        }

        switch networkError {
        case .unauthorized:
            return "Your TMDB token is not authorized."
        case .notFound:
            return "The requested content was not found."
        case .rateLimited:
            return "Too many requests. Please try again later."
        case .serverError:
            return "The server is unavailable. Please try again later."
        case .notConnected:
            return "No internet connection. Check your connection and try again."
        case .decodingFailed, .invalidResponse:
            return "The server returned an unexpected response."
        case .cancelled, .invalidURL, .transport, .httpStatus:
            return "Something went wrong. Please try again."
        }
    }
}
