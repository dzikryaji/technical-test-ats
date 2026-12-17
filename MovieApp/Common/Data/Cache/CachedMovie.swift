import Foundation
import SwiftData

@Model
final class CachedMovie {
    @Attribute(.unique) var id: Int
    var title: String
    var posterPath: String?
    var releaseDate: String
    var voteAverage: Double
    var overview: String
    var fetchedAt: Date

    init(movie: Movie, fetchedAt: Date) {
        id = movie.id
        title = movie.title
        posterPath = movie.posterPath
        releaseDate = movie.releaseDate
        voteAverage = movie.voteAverage
        overview = movie.overview
        self.fetchedAt = fetchedAt
    }

    func update(with movie: Movie, fetchedAt: Date) {
        title = movie.title
        posterPath = movie.posterPath
        releaseDate = movie.releaseDate
        voteAverage = movie.voteAverage
        overview = movie.overview
        self.fetchedAt = fetchedAt
    }
}
