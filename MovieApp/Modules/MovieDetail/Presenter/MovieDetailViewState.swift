import Foundation

enum MovieDetailViewState: Equatable, Sendable {
    case idle
    case loading
    case content(detail: MovieDetail, year: String, runtime: String, isFromCache: Bool, trailer: TrailerSheetItem?)
    case error(message: String)
}
