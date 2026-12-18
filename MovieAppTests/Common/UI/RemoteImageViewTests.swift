import Foundation
import Testing
@testable import MovieApp

struct RemoteImageViewTests {
    @Test
    @MainActor
    func returnsNilURLWhenPathIsMissing() {
        #expect(RemoteImageView.imageURL(path: nil, size: "w500") == nil)
    }

    @Test
    @MainActor
    func buildsTMDBImageURLWhenPathExists() {
        #expect(RemoteImageView.imageURL(path: "/poster.jpg", size: "w500") == URL(string: "https://image.tmdb.org/t/p/w500/poster.jpg"))
    }
}
