import Foundation
import Testing
@testable import MovieApp

struct MovieMapperTests {
    @Test
    func mapsMovieFields() {
        let dto = MovieDTO(
            id: 76341,
            title: "Mad Max: Fury Road",
            posterPath: "/path.jpg",
            releaseDate: "2015-05-15",
            voteAverage: 7.9,
            overview: "A story."
        )

        #expect(
            MovieMapper.map(dto) == Movie(
                id: 76341,
                title: "Mad Max: Fury Road",
                posterPath: "/path.jpg",
                releaseDate: "2015-05-15",
                voteAverage: 7.9,
                overview: "A story."
            )
        )
    }

    @Test
    func usesDefaultsForMissingOptionalFields() {
        let dto = MovieDTO(
            id: 1,
            title: "Untitled",
            posterPath: nil,
            releaseDate: nil,
            voteAverage: nil,
            overview: nil
        )

        #expect(
            MovieMapper.map(dto) == Movie(
                id: 1,
                title: "Untitled",
                posterPath: nil,
                releaseDate: "",
                voteAverage: 0,
                overview: ""
            )
        )
    }
}
