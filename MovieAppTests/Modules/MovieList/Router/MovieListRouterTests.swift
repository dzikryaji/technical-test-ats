import Foundation
import Testing
@testable import MovieApp

@MainActor
struct MovieListRouterTests {
    @Test
    func pushesMovieDetailRoute() {
        let navigator = NavigationRouter()
        let router = MovieListRouter(navigator: navigator)

        router.showMovieDetail(movieID: 76341)

        #expect(navigator.path == [.movieDetail(movieID: 76341)])
    }
}
