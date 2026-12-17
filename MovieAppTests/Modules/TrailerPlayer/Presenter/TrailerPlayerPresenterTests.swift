import Foundation
import Testing
@testable import MovieApp

@MainActor
struct TrailerPlayerPresenterTests {
    @Test
    func loadIfNeededMovesToLoadingOnce() {
        let presenter = TrailerPlayerPresenter(
            item: TrailerSheetItem(id: "1", name: "Trailer", key: "abc"),
            router: SpyTrailerPlayerRouter()
        )

        presenter.loadIfNeeded()
        presenter.loadIfNeeded()

        #expect(presenter.state == .loading)
    }

    @Test
    func didFinishLoadingMovesToReady() {
        let presenter = makePresenter()

        presenter.loadIfNeeded()
        presenter.didFinishLoading()

        #expect(presenter.state == .ready)
    }

    @Test
    func didFailLoadingMovesToFailed() {
        let presenter = makePresenter()

        presenter.loadIfNeeded()
        presenter.didFailLoading()

        #expect(presenter.state == .failed)
    }

    @Test
    func openInYouTubeRoutesURL() {
        let router = SpyTrailerPlayerRouter()
        let presenter = TrailerPlayerPresenter(
            item: TrailerSheetItem(id: "1", name: "Trailer", key: "abc123"),
            router: router
        )

        presenter.openInYouTube()

        #expect(router.openedURLs == [URL(string: "https://www.youtube.com/watch?v=abc123")])
    }

    private func makePresenter() -> TrailerPlayerPresenter {
        TrailerPlayerPresenter(
            item: TrailerSheetItem(id: "1", name: "Trailer", key: "abc"),
            router: SpyTrailerPlayerRouter()
        )
    }
}
