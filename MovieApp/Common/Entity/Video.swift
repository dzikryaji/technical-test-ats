import Foundation

struct Video: Hashable, Sendable, Identifiable {
    let id: String
    let name: String
    let key: String
    let site: String
    let type: String
    let official: Bool
}
