import Foundation

struct PreviewReviewListInteractor: ReviewListInteractorProtocol {
    func reviews(movieID: Int, page: Int) async throws -> Page<Review> {
        Page(
            items: [
                Review(
                    id: "1",
                    author: "Goddard",
                    content: "Pretty awesome movie. It shows what one crazy person can convince other crazy people to do.",
                    avatarURL: nil,
                    createdAt: "2018-06-09T17:51:53.359Z"
                ),
            ],
            page: 1,
            totalPages: 1,
            isFromCache: false
        )
    }
}
