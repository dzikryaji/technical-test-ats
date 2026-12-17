import Foundation

protocol MovieCache: Sendable {
    func genres() async throws -> CachedGenres?
    func saveGenres(_ genres: [Genre], fetchedAt: Date) async throws
}
