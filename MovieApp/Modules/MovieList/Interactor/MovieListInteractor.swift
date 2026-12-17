import Foundation

protocol MovieListInteractorProtocol: Sendable {
    func movies(genreID: Int, page: Int, forceRefresh: Bool) async throws -> Page<Movie>
}

struct MovieListInteractor: MovieListInteractorProtocol {
    private let repository: MovieRepository

    init(repository: MovieRepository) {
        self.repository = repository
    }

    func movies(genreID: Int, page: Int, forceRefresh: Bool) async throws -> Page<Movie> {
        try await repository.movies(genreID: genreID, page: page, forceRefresh: forceRefresh)
    }
}
