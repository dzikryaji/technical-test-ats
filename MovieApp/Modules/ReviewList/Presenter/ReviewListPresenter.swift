import Foundation
import Observation

@MainActor
@Observable
final class ReviewListPresenter {
    let movieID: Int

    private let interactor: ReviewListInteractorProtocol
    private let router: ReviewListRouterProtocol
    private var tracker = PaginationTracker<Review>()
    private var nextPageTask: Task<Void, Never>?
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

    func rowAppeared(_ id: String) {
        guard tracker.shouldLoadMore(after: id) else { return }
        startNextPageLoad()
    }

    func loadNextPageIfNeeded() async {
        startNextPageLoad()
        await nextPageTask?.value
    }

    func retry() async {
        if tracker.items.isEmpty {
            await loadFirstPage()
        } else {
            startNextPageLoad()
            await nextPageTask?.value
        }
    }

    private func startNextPageLoad() {
        guard tracker.begin() else { return }
        syncState()
        nextPageTask = Task { [weak self] in
            guard let self else { return }
            await self.fetchPage()
            self.nextPageTask = nil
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
                reviews: tracker.items,
                footer: tracker.footer,
                isFromCache: isFromCache
            )
        }
    }
}
