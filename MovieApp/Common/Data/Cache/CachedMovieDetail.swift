import Foundation
import SwiftData

@Model
final class CachedMovieDetail {
    @Attribute(.unique) var id: Int
    var title: String
    var posterPath: String?
    var backdropPath: String?
    var tagline: String
    var voteAverage: Double
    var releaseDate: String
    var runtime: Int?
    var genreIDs: [Int]
    var genreNames: [String]
    var overview: String
    var fetchedAt: Date

    init(detail: MovieDetail, fetchedAt: Date) {
        id = detail.id
        title = detail.title
        posterPath = detail.posterPath
        backdropPath = detail.backdropPath
        tagline = detail.tagline
        voteAverage = detail.voteAverage
        releaseDate = detail.releaseDate
        runtime = detail.runtime
        genreIDs = detail.genres.map(\.id)
        genreNames = detail.genres.map(\.name)
        overview = detail.overview
        self.fetchedAt = fetchedAt
    }

    func update(with detail: MovieDetail, fetchedAt: Date) {
        title = detail.title
        posterPath = detail.posterPath
        backdropPath = detail.backdropPath
        tagline = detail.tagline
        voteAverage = detail.voteAverage
        releaseDate = detail.releaseDate
        runtime = detail.runtime
        genreIDs = detail.genres.map(\.id)
        genreNames = detail.genres.map(\.name)
        overview = detail.overview
        self.fetchedAt = fetchedAt
    }
}
