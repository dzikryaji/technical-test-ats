import Foundation

protocol ReviewListInteractorProtocol: Sendable {
    func reviews(movieID: Int, page: Int) async throws -> Page<Review>
}

struct ReviewListInteractor: ReviewListInteractorProtocol {
    private let repository: MovieRepository

    init(repository: MovieRepository) {
        self.repository = repository
    }

    func reviews(movieID: Int, page: Int) async throws -> Page<Review> {
        try await repository.reviews(movieID: movieID, page: page)
    }
}
