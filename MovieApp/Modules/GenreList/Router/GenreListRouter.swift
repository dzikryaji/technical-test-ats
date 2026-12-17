import Foundation

@MainActor
protocol GenreListRouterProtocol {
    func showMovieList(genreID: Int, genreName: String)
}

@MainActor
struct GenreListRouter: GenreListRouterProtocol {
    private let navigator: NavigationRouter

    init(navigator: NavigationRouter) {
        self.navigator = navigator
    }

    func showMovieList(genreID: Int, genreName: String) {
        navigator.push(.movieList(genreID: genreID, genreName: genreName))
    }
}
