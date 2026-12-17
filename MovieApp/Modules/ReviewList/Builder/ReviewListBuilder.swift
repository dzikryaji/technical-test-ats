import Foundation

@MainActor
enum ReviewListBuilder {
    static func build(repository: MovieRepository, navigator: NavigationRouter, movieID: Int) -> ReviewListView {
        let interactor = ReviewListInteractor(repository: repository)
        let router = ReviewListRouter(navigator: navigator)
        let presenter = ReviewListPresenter(movieID: movieID, interactor: interactor, router: router)
        return ReviewListView(presenter: presenter)
    }
}
