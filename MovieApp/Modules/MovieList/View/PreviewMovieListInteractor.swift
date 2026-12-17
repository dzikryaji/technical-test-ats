import Foundation

struct PreviewMovieListInteractor: MovieListInteractorProtocol {
    func movies(genreID: Int, page: Int, forceRefresh: Bool) async throws -> Page<Movie> {
        Page(
            items: [
                Movie(
                    id: 1,
                    title: "Mad Max: Fury Road",
                    posterPath: nil,
                    releaseDate: "2015-05-15",
                    voteAverage: 8.1,
                    overview: "A story of survival."
                ),
            ],
            page: 1,
            totalPages: 1,
            isFromCache: false
        )
    }
}
