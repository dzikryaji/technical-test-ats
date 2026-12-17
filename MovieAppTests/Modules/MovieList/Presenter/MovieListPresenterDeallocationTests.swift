import Foundation
import Testing
@testable import MovieApp

@MainActor
struct MovieListPresenterDeallocationTests {
    @Test
    func presenterDeallocatesAfterRelease() async {
        weak var weakPresenter: MovieListPresenter?

        autoreleasepool {
            let presenter = MovieListPresenter(
                genreID: 28,
                genreName: "Action",
                interactor: MockMovieListInteractor(results: [
                    .success(Page(items: [], page: 1, totalPages: 0, isFromCache: false)),
                ]),
                router: SpyMovieListRouter()
            )
            weakPresenter = presenter
        }

        #expect(weakPresenter == nil)
    }
}
