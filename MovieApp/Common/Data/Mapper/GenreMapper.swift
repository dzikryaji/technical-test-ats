import Foundation

enum GenreMapper {
    static func map(_ dto: GenreDTO) -> Genre {
        Genre(id: dto.id, name: dto.name)
    }

    static func map(_ dtos: [GenreDTO]) -> [Genre] {
        dtos.map { map($0) }
    }
}
