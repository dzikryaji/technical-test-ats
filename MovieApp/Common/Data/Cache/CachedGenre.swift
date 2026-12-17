import Foundation
import SwiftData

@Model
final class CachedGenre {
    @Attribute(.unique) var id: Int
    var name: String
    var fetchedAt: Date

    init(id: Int, name: String, fetchedAt: Date) {
        self.id = id
        self.name = name
        self.fetchedAt = fetchedAt
    }
}
