import Foundation
import SwiftData

@Model
final class CachedPageRecord {
    static func key(genreID: Int, page: Int) -> String {
        "discover:\(genreID):\(page)"
    }

    @Attribute(.unique) var key: String
    var genreID: Int
    var movieIDs: [Int]
    var totalPages: Int
    var fetchedAt: Date

    init(key: String, genreID: Int, movieIDs: [Int], totalPages: Int, fetchedAt: Date) {
        self.key = key
        self.genreID = genreID
        self.movieIDs = movieIDs
        self.totalPages = totalPages
        self.fetchedAt = fetchedAt
    }
}
