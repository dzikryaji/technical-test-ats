import Foundation
import Observation

@MainActor
@Observable
final class MovieDetailPresenter {
    let movieID: Int

    private let interactor: MovieDetailInteractorProtocol
    private let router: MovieDetailRouterProtocol
    private(set) var state: MovieDetailViewState = .idle
    private var hasLoaded = false

    var title: String {
        if case let .content(detail, _, _, _, _) = state { return detail.title }
        return "Movie"
    }

    init(
        movieID: Int,
        interactor: MovieDetailInteractorProtocol,
        router: MovieDetailRouterProtocol
    ) {
        self.movieID = movieID
        self.interactor = interactor
        self.router = router
    }

    func loadIfNeeded() async {
        guard !hasLoaded else { return }
        await load(showLoading: true)
    }

    func retry() async {
        await load(showLoading: true)
    }

    func showReviews() {
        router.showReviews(movieID: movieID)
    }

    func playTrailer() {
        guard case let .content(_, _, _, _, trailer) = state, let trailer else { return }
        router.showTrailer(trailer)
    }

    private func load(showLoading: Bool) async {
        if showLoading || !hasLoaded {
            state = .loading
        }

        do {
            let loaded = try await interactor.detail(id: movieID)
            let trailer = await loadTrailer()
            hasLoaded = true
            state = .content(
                detail: loaded.value,
                year: Self.year(for: loaded.value.releaseDate),
                runtime: Self.runtimeText(for: loaded.value.runtime),
                isFromCache: loaded.isFromCache,
                trailer: trailer
            )
        } catch {
            if PresentationErrorMessage.isCancellation(error) {
                if !hasLoaded {
                    state = .idle
                }
                return
            }
            state = .error(message: PresentationErrorMessage.message(for: error))
        }
    }

    private func loadTrailer() async -> TrailerSheetItem? {
        do {
            let loaded = try await interactor.trailer(movieID: movieID)
            guard let video = loaded.value else { return nil }
            return TrailerSheetItem(id: video.id, name: video.name, key: video.key)
        } catch {
            return nil
        }
    }

    private static func year(for releaseDate: String) -> String {
        guard releaseDate.count >= 4 else { return "Unknown year" }
        return String(releaseDate.prefix(4))
    }

    private static func runtimeText(for minutes: Int?) -> String {
        guard let minutes, minutes > 0 else { return "Runtime unavailable" }
        let hours = minutes / 60
        let remainder = minutes % 60
        if hours == 0 { return "\(remainder)m" }
        if remainder == 0 { return "\(hours)h" }
        return "\(hours)h \(remainder)m"
    }
}
