import Foundation

struct Page<Value: Sendable>: Sendable, Equatable where Value: Equatable {
    let items: [Value]
    let page: Int
    let totalPages: Int
    let isFromCache: Bool
}
