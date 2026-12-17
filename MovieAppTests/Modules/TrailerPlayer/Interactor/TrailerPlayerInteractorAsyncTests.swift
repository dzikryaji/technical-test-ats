import Foundation
import Testing
@testable import MovieApp

struct TrailerPlayerInteractorAsyncTests {
    @Test
    func returnsSelectedTrailerFromRepository() async throws {
        let repository = StubMovieRepository()
        let videos = [Video(id: "1", name: "Official Trailer", key: "abc", site: "YouTube", type: "Trailer", official: true)]
        await repository.setVideosResult(.success(Loaded(value: videos, isFromCache: false)))
        let interactor = TrailerPlayerInteractor(repository: repository)

        let loaded = try await interactor.trailer(movieID: 5)

        #expect(loaded.value?.key == "abc")
        #expect(loaded.isFromCache == false)
    }
}
