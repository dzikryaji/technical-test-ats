import Foundation

struct CachedVideos: Sendable, Equatable {
    let videos: [Video]
    let fetchedAt: Date
}
