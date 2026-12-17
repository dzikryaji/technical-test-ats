import Foundation

enum AppRoute: Hashable, Sendable {
    case movieList(genreID: Int, genreName: String)
    case movieDetail(movieID: Int)
    case reviews(movieID: Int)
}
