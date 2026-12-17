import Foundation
import SwiftData

@ModelActor
actor SwiftDataMovieCache: MovieCache {
    func genres() async throws -> CachedGenres? {
        let descriptor = FetchDescriptor<CachedGenre>(sortBy: [SortDescriptor(\.name)])
        let rows = try modelContext.fetch(descriptor)

        guard let first = rows.first else {
            return nil
        }

        let fetchedAt = rows.map(\.fetchedAt).min() ?? first.fetchedAt
        let genres = rows.map { Genre(id: $0.id, name: $0.name) }
        return CachedGenres(genres: genres, fetchedAt: fetchedAt)
    }

    func saveGenres(_ genres: [Genre], fetchedAt: Date) async throws {
        try modelContext.delete(model: CachedGenre.self)

        for genre in genres {
            modelContext.insert(CachedGenre(id: genre.id, name: genre.name, fetchedAt: fetchedAt))
        }

        try modelContext.save()
    }
}
