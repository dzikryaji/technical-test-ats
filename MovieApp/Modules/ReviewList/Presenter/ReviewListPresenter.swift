import Foundation
import Observation

@MainActor
@Observable
final class ReviewListPresenter {
    let movieID: Int

    private let interactor: ReviewListInteractorProtocol
    private let router: ReviewListRouterProtocol
    private var tracker = PaginationTracker<Review>()
    private(set) var state: ReviewListViewState = .idle
    private var hasLoaded = false
    private var isFromCache = false

    init(movieID: Int, interactor: ReviewListInteractorProtocol, router: ReviewListRouterProtocol) {
        self.movieID = movieID
        self.interactor = interactor
        self.router = router
    }

    func loadIfNeeded() async {
        guard !hasLoaded else { return }
        await loadFirstPage()
    }

    func loadNextPageIfNeeded() async {
        guard tracker.begin() else { return }
        syncState()
        await fetchPage()
    }

    func retry() async {
        if tracker.items.isEmpty {
            await loadFirstPage()
        } else {
            await loadNextPageIfNeeded()
        }
    }

    private func loadFirstPage() async {
        if tracker.items.isEmpty {
            state = .loading
        }

        tracker.reset()
        guard tracker.begin() else { return }
        await fetchPage()
    }

    private func fetchPage() async {
        let page = tracker.nextPage

        do {
            let result = try await interactor.reviews(movieID: movieID, page: page)
            tracker.finish(result)
            isFromCache = result.isFromCache
            hasLoaded = true
            syncState()
        } catch {
            tracker.fail()
            if PresentationErrorMessage.isCancellation(error) {
                if tracker.items.isEmpty {
                    state = .idle
                } else {
                    syncState()
                }
                return
            }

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
                reviews: tracker.items,
                footer: tracker.footer,
                isFromCache: isFromCache
            )
        }
    }
}
