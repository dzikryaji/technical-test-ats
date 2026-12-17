import Foundation

enum MovieDetailMapper {
    static func map(_ dto: MovieDetailDTO) -> MovieDetail {
        MovieDetail(
            id: dto.id,
            title: dto.title,
            posterPath: dto.posterPath,
            backdropPath: dto.backdropPath,
            tagline: dto.tagline ?? "",
            voteAverage: dto.voteAverage ?? 0,
            releaseDate: dto.releaseDate ?? "",
            runtime: dto.runtime,
            genres: GenreMapper.map(dto.genres),
            overview: dto.overview ?? ""
        )
    }
}
