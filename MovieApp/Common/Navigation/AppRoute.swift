import Foundation

enum AppRoute: Hashable, Sendable {
    case movieList(genreID: Int, genreName: String)
}
