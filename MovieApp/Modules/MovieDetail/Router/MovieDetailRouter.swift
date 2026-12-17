import Foundation

@MainActor
protocol MovieDetailRouterProtocol: Sendable {
    func showReviews(movieID: Int)
}

@MainActor
struct MovieDetailRouter: MovieDetailRouterProtocol {
    private let navigator: NavigationRouter

    init(navigator: NavigationRouter) {
        self.navigator = navigator
    }

    func showReviews(movieID: Int) {
        navigator.push(.reviews(movieID: movieID))
    }
}
