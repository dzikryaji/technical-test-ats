import Foundation
import Testing
@testable import MovieApp

@MainActor
struct ReviewListRouterTests {
    @Test
    func buildDoesNotChangeNavigationPath() {
        let navigator = NavigationRouter()
        let router = ReviewListRouter(navigator: navigator)

        _ = router
        #expect(navigator.path.isEmpty)
    }
}
