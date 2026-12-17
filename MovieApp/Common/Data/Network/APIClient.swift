import Foundation

protocol APIClient: Sendable {
    func get<T: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> T
}
