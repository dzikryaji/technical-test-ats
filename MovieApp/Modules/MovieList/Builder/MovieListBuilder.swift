import Foundation

@MainActor
enum MovieListBuilder {
    static func build(
        repository: MovieRepository,
        navigator: NavigationRouter,
        genreID: Int,
        genreName: String
    ) -> MovieListView {
        let interactor = MovieListInteractor(repository: repository)
        let router = MovieListRouter(navigator: navigator)
        let presenter = MovieListPresenter(
            genreID: genreID,
            genreName: genreName,
            interactor: interactor,
            router: router
        )
        return MovieListView(presenter: presenter)
    }
}
