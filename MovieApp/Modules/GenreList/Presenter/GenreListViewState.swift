import Foundation

enum GenreListViewState: Equatable {
    case idle
    case loading
    case refreshing(genres: [Genre], isFromCache: Bool)
    case content(genres: [Genre], isFromCache: Bool)
    case empty(isFromCache: Bool)
    case error(message: String)
}
