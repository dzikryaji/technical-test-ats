import Foundation
import Testing
@testable import MovieApp

struct MovieListInteractorTests {
    @Test
    func forwardsMovieRequestToRepository() async throws {
        let repository = StubMovieRepository()
        await repository.setMoviesResult(.success(Page(items: [Movie(id: 1, title: "A", posterPath: nil, releaseDate: "2020-01-01", voteAverage: 7, overview: "")], page: 1, totalPages: 1, isFromCache: false)))
        let interactor = MovieListInteractor(repository: repository)

        let page = try await interactor.movies(genreID: 28, page: 1, forceRefresh: true)

        #expect(page.items.first?.id == 1)
        let call = await repository.moviesCall()
        #expect(call?.0 == 28)
        #expect(call?.1 == 1)
        #expect(call?.2 == true)
    }
}
