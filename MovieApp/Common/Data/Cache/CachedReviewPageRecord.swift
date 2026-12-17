import Foundation
import SwiftData

@Model
final class CachedReviewPageRecord {
    @Attribute(.unique) var key: String
    var movieID: Int
    var reviewIDs: [String]
    var totalPages: Int
    var fetchedAt: Date

    init(key: String, movieID: Int, reviewIDs: [String], totalPages: Int, fetchedAt: Date) {
        self.key = key
        self.movieID = movieID
        self.reviewIDs = reviewIDs
        self.totalPages = totalPages
        self.fetchedAt = fetchedAt
    }

    static func key(movieID: Int, page: Int) -> String {
        "reviews:\(movieID):\(page)"
    }
}
