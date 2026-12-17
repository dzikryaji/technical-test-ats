import Foundation
import SwiftData

@Model
final class CachedReview {
    @Attribute(.unique) var id: String
    var author: String
    var content: String
    var avatarURLString: String?
    var createdAt: String
    var fetchedAt: Date

    init(review: Review, fetchedAt: Date) {
        id = review.id
        author = review.author
        content = review.content
        avatarURLString = review.avatarURL?.absoluteString
        createdAt = review.createdAt
        self.fetchedAt = fetchedAt
    }

    func update(with review: Review, fetchedAt: Date) {
        author = review.author
        content = review.content
        avatarURLString = review.avatarURL?.absoluteString
        createdAt = review.createdAt
        self.fetchedAt = fetchedAt
    }
}
