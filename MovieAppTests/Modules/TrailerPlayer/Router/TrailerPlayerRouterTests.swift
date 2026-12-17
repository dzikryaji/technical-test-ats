import Foundation
import Testing
@testable import MovieApp

@MainActor
struct TrailerPlayerRouterTests {
    @Test
    func openYouTubeCallsHandler() {
        var opened: [URL] = []
        let router = TrailerPlayerRouter { url in opened.append(url) }
        let url = URL(string: "https://www.youtube.com/watch?v=abc123")!

        router.openYouTube(url)

        #expect(opened == [url])
    }
}
