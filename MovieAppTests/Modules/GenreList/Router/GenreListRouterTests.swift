import Testing
@testable import MovieApp

@MainActor
struct GenreListRouterTests {
    @Test
    func pushesMovieListRoute() {
        let navigator = NavigationRouter()
        let router = GenreListRouter(navigator: navigator)

        router.showMovieList(genreID: 28, genreName: "Action")

        #expect(navigator.path == [.movieList(genreID: 28, genreName: "Action")])
    }

    @Test
    func appendsRoutesInOrder() {
        let navigator = NavigationRouter()
        let router = GenreListRouter(navigator: navigator)

        router.showMovieList(genreID: 28, genreName: "Action")
        router.showMovieList(genreID: 35, genreName: "Comedy")

        #expect(navigator.path == [
            .movieList(genreID: 28, genreName: "Action"),
            .movieList(genreID: 35, genreName: "Comedy"),
        ])
    }
}
