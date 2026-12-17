import Foundation

struct MovieDetail: Hashable, Sendable, Identifiable {
    let id: Int
    let title: String
    let posterPath: String?
    let backdropPath: String?
    let tagline: String
    let voteAverage: Double
    let releaseDate: String
    let runtime: Int?
    let genres: [Genre]
    let overview: String
}
