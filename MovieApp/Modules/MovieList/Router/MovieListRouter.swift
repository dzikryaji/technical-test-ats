import Foundation

@MainActor
protocol MovieListRouterProtocol {
    func showMovieDetail(movieID: Int)
}

@MainActor
struct MovieListRouter: MovieListRouterProtocol {
    private let navigator: NavigationRouter

    init(navigator: NavigationRouter) {
        self.navigator = navigator
    }

    func showMovieDetail(movieID: Int) {
        navigator.push(.movieDetail(movieID: movieID))
    }
}
