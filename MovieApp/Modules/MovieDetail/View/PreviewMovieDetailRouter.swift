import Foundation

@MainActor
struct PreviewMovieDetailRouter: MovieDetailRouterProtocol {
    func showReviews(movieID: Int) {}
    func showTrailer(_ item: TrailerSheetItem) {}
}
