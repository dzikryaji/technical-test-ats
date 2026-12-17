import Foundation
import Testing
@testable import MovieApp

@MainActor
struct MovieDetailRouterTests {
    @Test
    func showReviewsPushesReviewsRoute() {
        let navigator = NavigationRouter()
        let router = MovieDetailRouter(navigator: navigator)

        router.showReviews(movieID: 76341)

        #expect(navigator.path == [.reviews(movieID: 76341)])
    }
}
