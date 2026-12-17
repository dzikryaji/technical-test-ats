import Foundation

struct GenreResponseDTO: Decodable, Sendable, Equatable {
    let genres: [GenreDTO]
}
