import Foundation

struct CachedReviews: Sendable, Equatable {
    let reviews: [Review]
    let totalPages: Int
    let fetchedAt: Date
}
