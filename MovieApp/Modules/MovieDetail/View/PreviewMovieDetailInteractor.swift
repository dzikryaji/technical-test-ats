import Foundation

struct PreviewMovieDetailInteractor: MovieDetailInteractorProtocol {
    static let detail = MovieDetail(
        id: 76341,
        title: "Mad Max: Fury Road",
        posterPath: nil,
        backdropPath: nil,
        tagline: "What a lovely day.",
        voteAverage: 7.9,
        releaseDate: "2015-05-15",
        runtime: 120,
        genres: [Genre(id: 28, name: "Action")],
        overview: "An apocalyptic story of survival."
    )

    func detail(id: Int) async throws -> Loaded<MovieDetail> {
        Loaded(value: Self.detail, isFromCache: false)
    }

    func trailer(movieID: Int) async throws -> Loaded<Video?> {
        Loaded(value: nil, isFromCache: false)
    }
}
