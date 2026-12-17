import Foundation

@MainActor
enum GenreListBuilder {
    static func build(repository: MovieRepository, navigator: NavigationRouter) -> GenreListView {
        let interactor = GenreListInteractor(repository: repository)
        let router = GenreListRouter(navigator: navigator)
        let presenter = GenreListPresenter(interactor: interactor, router: router)
        return GenreListView(presenter: presenter)
    }
}
