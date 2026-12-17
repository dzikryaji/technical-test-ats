import Foundation

struct Movie: Hashable, Sendable, Identifiable {
    let id: Int
    let title: String
    let posterPath: String?
    let releaseDate: String
    let voteAverage: Double
    let overview: String
}
