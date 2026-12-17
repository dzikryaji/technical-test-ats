import Foundation

struct ReviewDTO: Decodable, Sendable {
    struct AuthorDetailsDTO: Decodable, Sendable {
        let avatarPath: String?
    }

    let id: String
    let author: String?
    let authorDetails: AuthorDetailsDTO?
    let content: String?
    let createdAt: String?
}
