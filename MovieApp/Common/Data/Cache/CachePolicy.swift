import Foundation

struct CachePolicy: Sendable, Equatable {
    let genresTimeToLive: TimeInterval

    static let `default` = CachePolicy(genresTimeToLive: 7 * 24 * 60 * 60)

    func isFresh(fetchedAt: Date, now: Date) -> Bool {
        now.timeIntervalSince(fetchedAt) < genresTimeToLive
    }
}
