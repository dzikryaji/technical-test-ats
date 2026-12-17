import Foundation

protocol MovieCache: Sendable {
    func genres() async throws -> CachedGenres?
    func saveGenres(_ genres: [Genre], fetchedAt: Date) async throws
    func movies(genreID: Int, page: Int) async throws -> CachedMovies?
    func saveMovies(
        _ movies: [Movie],
        genreID: Int,
        page: Int,
        totalPages: Int,
        fetchedAt: Date
    ) async throws
    func clearMoviePages(genreID: Int) async throws
    func movieDetail(id: Int) async throws -> CachedDetail?
    func saveMovieDetail(_ detail: MovieDetail, fetchedAt: Date) async throws
    func reviews(movieID: Int, page: Int) async throws -> CachedReviews?
    func saveReviews(
        _ reviews: [Review],
        movieID: Int,
        page: Int,
        totalPages: Int,
        fetchedAt: Date
    ) async throws
    func videos(movieID: Int) async throws -> CachedVideos?
    func saveVideos(_ videos: [Video], movieID: Int, fetchedAt: Date) async throws
    func evictExpired(before date: Date) async throws
}
