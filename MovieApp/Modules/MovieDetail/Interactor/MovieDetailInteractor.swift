import Foundation

protocol MovieDetailInteractorProtocol: Sendable {
    func detail(id: Int) async throws -> Loaded<MovieDetail>
}

struct MovieDetailInteractor: MovieDetailInteractorProtocol {
    private let repository: MovieRepository

    init(repository: MovieRepository) {
        self.repository = repository
    }

    func detail(id: Int) async throws -> Loaded<MovieDetail> {
        try await repository.movieDetail(id: id)
    }
}
