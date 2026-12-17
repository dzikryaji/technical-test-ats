import Foundation

enum ReviewListViewState: Equatable, Sendable {
    case idle
    case loading
    case content(reviews: [Review], footer: PaginationFooter, isFromCache: Bool)
    case empty(isFromCache: Bool)
    case error(message: String)
}
