import Foundation

@MainActor
enum MovieDetailBuilder {
    static func build(
        repository: MovieRepository,
        navigator: NavigationRouter,
        movieID: Int
    ) -> MovieDetailView {
        let interactor = MovieDetailInteractor(repository: repository)
        let router = MovieDetailRouter(navigator: navigator)
        let presenter = MovieDetailPresenter(
            movieID: movieID,
            interactor: interactor,
            router: router
        )
        return MovieDetailView(presenter: presenter)
    }
}
