import Foundation

enum MovieMapper {
    static func map(_ dto: MovieDTO) -> Movie {
        Movie(
            id: dto.id,
            title: dto.title,
            posterPath: dto.posterPath,
            releaseDate: dto.releaseDate ?? "",
            voteAverage: dto.voteAverage ?? 0,
            overview: dto.overview ?? ""
        )
    }

    static func map(_ dtos: [MovieDTO]) -> [Movie] {
        dtos.map { map($0) }
    }
}
