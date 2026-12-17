import Foundation

struct CachedGenres: Sendable, Equatable {
    let genres: [Genre]
    let fetchedAt: Date
}
