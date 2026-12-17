import Foundation

protocol GenreListInteractorProtocol: Sendable {
    func fetchGenres() async throws -> Loaded<[Genre]>
}

struct GenreListInteractor: GenreListInteractorProtocol {
    private let repository: MovieRepository

    init(repository: MovieRepository) {
        self.repository = repository
    }

    func fetchGenres() async throws -> Loaded<[Genre]> {
        try await repository.genres()
    }
}
