import Foundation

enum VideoMapper {
    static func map(_ dto: VideoDTO) -> Video {
        Video(
            id: dto.id,
            name: dto.name,
            key: dto.key,
            site: dto.site,
            type: dto.type,
            official: dto.official ?? false
        )
    }

    static func map(_ dtos: [VideoDTO]) -> [Video] {
        dtos.map(map)
    }
}
