import Foundation
import Testing
@testable import MovieApp

struct ReviewMapperTests {
    @Test
    func mapsReviewAndNormalizesAvatarPath() {
        let dto = ReviewDTO(
            id: "abc",
            author: "Goddard",
            authorDetails: .init(avatarPath: "/https://secure.gravatar.com/avatar/f248.jpg"),
            content: "Great movie.",
            createdAt: "2018-06-09T17:51:53.359Z"
        )

        let review = ReviewMapper.map(dto)

        #expect(review.id == "abc")
        #expect(review.author == "Goddard")
        #expect(review.content == "Great movie.")
        #expect(review.avatarURL == URL(string: "https://secure.gravatar.com/avatar/f248.jpg"))
        #expect(review.createdAt == "2018-06-09T17:51:53.359Z")
    }

    @Test
    func mapsMissingFieldsToDefaults() {
        let dto = ReviewDTO(
            id: "1",
            author: nil,
            authorDetails: .init(avatarPath: nil),
            content: nil,
            createdAt: nil
        )

        let review = ReviewMapper.map(dto)

        #expect(review.author == "Anonymous")
        #expect(review.content == "")
        #expect(review.avatarURL == nil)
        #expect(review.createdAt == "")
    }

    @Test
    func mapsRelativeAvatarPathToTMDBURL() {
        let url = ReviewMapper.avatarURL(from: "/4KVM1VkqmXLOuwj1jjaSdxbvBDk.jpg")

        #expect(url == URL(string: "https://image.tmdb.org/t/p/w185/4KVM1VkqmXLOuwj1jjaSdxbvBDk.jpg"))
    }
}
