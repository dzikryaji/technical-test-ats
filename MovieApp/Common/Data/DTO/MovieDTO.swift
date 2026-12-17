import Foundation

struct MovieDTO: Decodable, Sendable, Equatable {
    let id: Int
    let title: String
    let posterPath: String?
    let releaseDate: String?
    let voteAverage: Double?
    let overview: String?
}
