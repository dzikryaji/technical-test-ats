import Foundation

enum MovieListViewState: Equatable, Sendable {
    case idle
    case loading
    case refreshing(movies: [Movie], isFromCache: Bool)
    case content(movies: [Movie], footer: PaginationFooter, isFromCache: Bool, refreshErrorMessage: String? = nil)
    case empty(isFromCache: Bool)
    case error(message: String)
}
