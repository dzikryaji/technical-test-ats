import Foundation

struct PagedResponseDTO<Result: Decodable & Sendable>: Decodable, Sendable {
    let page: Int
    let results: [Result]
    let totalPages: Int
}
