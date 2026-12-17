import Foundation

struct Review: Hashable, Sendable, Identifiable {
    let id: String
    let author: String
    let content: String
    let avatarURL: URL?
    let createdAt: String
}
