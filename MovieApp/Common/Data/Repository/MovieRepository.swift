import Foundation

protocol MovieRepository: Sendable {
    func genres() async throws -> Loaded<[Genre]>
    func movies(genreID: Int, page: Int, forceRefresh: Bool) async throws -> Page<Movie>
    func movieDetail(id: Int) async throws -> Loaded<MovieDetail>
}
