import Foundation

protocol MovieRepository: Sendable {
    func genres() async throws -> Loaded<[Genre]>
}
