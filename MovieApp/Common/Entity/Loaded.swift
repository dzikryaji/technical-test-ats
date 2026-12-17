import Foundation

struct Loaded<Value: Sendable>: Sendable {
    let value: Value
    let isFromCache: Bool
}

extension Loaded: Equatable where Value: Equatable {}
