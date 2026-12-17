import Foundation

enum MovieDetailViewState: Equatable, Sendable {
    case idle
    case loading
    case content(detail: MovieDetail, year: String, runtime: String, isFromCache: Bool)
    case error(message: String)
}
