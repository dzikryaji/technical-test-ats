import Foundation
import Observation

@MainActor
@Observable
final class TrailerPlayerPresenter {
    let item: TrailerSheetItem

    private let router: TrailerPlayerRouterProtocol
    private(set) var state: TrailerPlayerViewState = .idle
    private var hasStarted = false

    init(item: TrailerSheetItem, router: TrailerPlayerRouterProtocol) {
        self.item = item
        self.router = router
    }

    func loadIfNeeded() {
        guard !hasStarted else { return }
        hasStarted = true
        state = .loading
    }

    func didFinishLoading() {
        state = .ready
    }

    func didFailLoading() {
        state = .failed
    }

    func openInYouTube() {
        guard let url = item.youtubeURL else { return }
        router.openYouTube(url)
    }
}
