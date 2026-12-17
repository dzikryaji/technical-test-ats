import Foundation

enum NetworkError: Error, Equatable, Sendable {
    case invalidURL
    case invalidResponse
    case unauthorized
    case notFound
    case rateLimited
    case serverError
    case httpStatus(Int)
    case decodingFailed
    case notConnected
    case cancelled
    case transport
}
