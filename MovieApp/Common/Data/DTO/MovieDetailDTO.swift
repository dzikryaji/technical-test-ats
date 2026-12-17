import Foundation

struct MovieDetailDTO: Decodable, Sendable {
    let id: Int
    let title: String
    let posterPath: String?
    let backdropPath: String?
    let tagline: String?
    let voteAverage: Double?
    let releaseDate: String?
    let runtime: Int?
    let genres: [GenreDTO]
    let overview: String?
}
