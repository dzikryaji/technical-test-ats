import Foundation
import Testing
@testable import MovieApp

struct MovieDetailInteractorTests {
    @Test
    func forwardsDetailRequestToRepository() async throws {
        let repository = StubMovieRepository()
        let detail = MovieDetail(id: 1, title: "T", posterPath: nil, backdropPath: nil, tagline: "", voteAverage: 1, releaseDate: "2020-01-01", runtime: 100, genres: [], overview: "")
        await repository.setDetailResult(.success(Loaded(value: detail, isFromCache: false)))
        let interactor = MovieDetailInteractor(repository: repository)

        let loaded = try await interactor.detail(id: 1)

        #expect(loaded.value == detail)
    }

    @Test
    func selectsTrailerFromRepositoryVideos() async throws {
        let repository = StubMovieRepository()
        let videos = [
            Video(id: "1", name: "Clip", key: "a", site: "YouTube", type: "Clip", official: true),
            Video(id: "2", name: "Trailer", key: "b", site: "YouTube", type: "Trailer", official: false),
        ]
        await repository.setVideosResult(.success(Loaded(value: videos, isFromCache: true)))
        let interactor = MovieDetailInteractor(repository: repository)

        let loaded = try await interactor.trailer(movieID: 7)

        #expect(loaded.value?.id == "2")
        #expect(loaded.isFromCache == true)
    }
}
