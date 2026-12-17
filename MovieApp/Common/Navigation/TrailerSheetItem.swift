import Foundation

struct TrailerSheetItem: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let key: String

    var youtubeURL: URL? {
        URL(string: "https://www.youtube.com/watch?v=\(key)")
    }

    var embedURL: URL? {
        URL(string: "https://www.youtube.com/embed/\(key)")
    }
}
