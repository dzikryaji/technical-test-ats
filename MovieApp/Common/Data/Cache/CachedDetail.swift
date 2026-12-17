import Foundation

struct CachedDetail: Sendable, Equatable {
    let detail: MovieDetail
    let fetchedAt: Date
}
