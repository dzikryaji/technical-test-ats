import Foundation
import Testing
@testable import MovieApp

struct GenreMapperTests {
    @Test
    func mapsSingleGenre() {
        let genre = GenreMapper.map(GenreDTO(id: 28, name: "Action"))
        #expect(genre == Genre(id: 28, name: "Action"))
    }

    @Test
    func mapsGenreListKeepingOrder() {
        let genres = GenreMapper.map([
            GenreDTO(id: 35, name: "Comedy"),
            GenreDTO(id: 28, name: "Action"),
        ])

        #expect(genres == [
            Genre(id: 35, name: "Comedy"),
            Genre(id: 28, name: "Action"),
        ])
    }
}
