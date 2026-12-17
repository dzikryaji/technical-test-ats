import Foundation

protocol MovieDetailInteractorProtocol: Sendable {
    func detail(id: Int) async throws -> Loaded<MovieDetail>
    func trailer(movieID: Int) async throws -> Loaded<Video?>
}

struct MovieDetailInteractor: MovieDetailInteractorProtocol {
    private let repository: MovieRepository

    init(repository: MovieRepository) {
        self.repository = repository
    }

    func detail(id: Int) async throws -> Loaded<MovieDetail> {
        try await repository.movieDetail(id: id)
    }

    func trailer(movieID: Int) async throws -> Loaded<Video?> {
        let loaded = try await repository.videos(movieID: movieID)
        return Loaded(value: TrailerPlayerInteractor.selectTrailer(from: loaded.value), isFromCache: loaded.isFromCache)
    }
}
