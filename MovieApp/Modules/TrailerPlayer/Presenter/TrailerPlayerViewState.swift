import Foundation

enum TrailerPlayerViewState: Equatable, Sendable {
    case idle
    case loading
    case ready
    case failed
}
