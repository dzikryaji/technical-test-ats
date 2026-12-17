import Foundation

@MainActor
enum ReviewListBuilder {
    static func build(repository: MovieRepository, movieID: Int) -> ReviewListView {
        let interactor = ReviewListInteractor(repository: repository)
        let presenter = ReviewListPresenter(movieID: movieID, interactor: interactor)
        return ReviewListView(presenter: presenter)
    }
}
