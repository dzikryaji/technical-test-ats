import Foundation

struct CachedMovies: Sendable, Equatable {
    let movies: [Movie]
    let totalPages: Int
    let fetchedAt: Date
}
