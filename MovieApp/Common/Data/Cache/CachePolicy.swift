import Foundation

struct CachePolicy: Sendable, Equatable {
    let genresTimeToLive: TimeInterval
    let discoverTimeToLive: TimeInterval
    let detailTimeToLive: TimeInterval
    let reviewTimeToLive: TimeInterval
    let videoTimeToLive: TimeInterval

    static let `default` = CachePolicy(
        genresTimeToLive: 7 * 24 * 60 * 60,
        discoverTimeToLive: 60 * 60,
        detailTimeToLive: 24 * 60 * 60,
        reviewTimeToLive: 24 * 60 * 60,
        videoTimeToLive: 24 * 60 * 60
    )

    func isFresh(fetchedAt: Date, now: Date) -> Bool {
        isFresh(fetchedAt: fetchedAt, now: now, timeToLive: genresTimeToLive)
    }

    func isFresh(fetchedAt: Date, now: Date, timeToLive: TimeInterval) -> Bool {
        now.timeIntervalSince(fetchedAt) < timeToLive
    }
}
