#if DEBUG
import Foundation

@MainActor
struct PreviewGenreListRouter: GenreListRouterProtocol {
    func showMovieList(genreID: Int, genreName: String) {}
}
#endif
