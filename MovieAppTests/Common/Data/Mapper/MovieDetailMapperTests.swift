import Foundation
import Testing
@testable import MovieApp

struct MovieDetailMapperTests {
    @Test
    func mapsFullDetail() {
        let dto = MovieDetailDTO(
            id: 76341,
            title: "Mad Max: Fury Road",
            posterPath: "/poster.jpg",
            backdropPath: "/backdrop.jpg",
            tagline: "What a lovely day.",
            voteAverage: 7.9,
            releaseDate: "2015-05-15",
            runtime: 120,
            genres: [GenreDTO(id: 28, name: "Action")],
            overview: "An apocalyptic story of survival."
        )

        let detail = MovieDetailMapper.map(dto)

        #expect(detail.id == 76341)
        #expect(detail.title == "Mad Max: Fury Road")
        #expect(detail.posterPath == "/poster.jpg")
        #expect(detail.backdropPath == "/backdrop.jpg")
        #expect(detail.tagline == "What a lovely day.")
        #expect(detail.voteAverage == 7.9)
        #expect(detail.releaseDate == "2015-05-15")
        #expect(detail.runtime == 120)
        #expect(detail.genres == [Genre(id: 28, name: "Action")])
        #expect(detail.overview == "An apocalyptic story of survival.")
    }

    @Test
    func mapsMissingOptionalFieldsToSafeDefaults() {
        let dto = MovieDetailDTO(
            id: 42,
            title: "Untitled",
            posterPath: nil,
            backdropPath: nil,
            tagline: nil,
            voteAverage: nil,
            releaseDate: nil,
            runtime: nil,
            genres: [],
            overview: nil
        )

        let detail = MovieDetailMapper.map(dto)

        #expect(detail.posterPath == nil)
        #expect(detail.backdropPath == nil)
        #expect(detail.tagline == "")
        #expect(detail.voteAverage == 0)
        #expect(detail.releaseDate == "")
        #expect(detail.runtime == nil)
        #expect(detail.genres.isEmpty)
        #expect(detail.overview == "")
    }
}
