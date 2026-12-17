import Foundation
import SwiftData

@Model
final class CachedVideoList {
    @Attribute(.unique) var movieID: Int
    var ids: [String]
    var names: [String]
    var keys: [String]
    var sites: [String]
    var types: [String]
    var officials: [Bool]
    var fetchedAt: Date

    init(movieID: Int, videos: [Video], fetchedAt: Date) {
        self.movieID = movieID
        ids = videos.map(\.id)
        names = videos.map(\.name)
        keys = videos.map(\.key)
        sites = videos.map(\.site)
        types = videos.map(\.type)
        officials = videos.map(\.official)
        self.fetchedAt = fetchedAt
    }

    func update(movieID: Int, videos: [Video], fetchedAt: Date) {
        self.movieID = movieID
        ids = videos.map(\.id)
        names = videos.map(\.name)
        keys = videos.map(\.key)
        sites = videos.map(\.site)
        types = videos.map(\.type)
        officials = videos.map(\.official)
        self.fetchedAt = fetchedAt
    }
}
