import Foundation

struct VideoResponseDTO: Decodable, Sendable {
    let results: [VideoDTO]
}

struct VideoDTO: Decodable, Sendable {
    let id: String
    let name: String
    let key: String
    let site: String
    let type: String
    let official: Bool?
}
