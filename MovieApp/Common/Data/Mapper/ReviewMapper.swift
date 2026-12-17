import Foundation

enum ReviewMapper {
    static func map(_ dto: ReviewDTO) -> Review {
        Review(
            id: dto.id,
            author: normalizedAuthor(dto.author),
            content: dto.content ?? "",
            avatarURL: avatarURL(from: dto.authorDetails?.avatarPath),
            createdAt: dto.createdAt ?? ""
        )
    }

    static func map(_ dtos: [ReviewDTO]) -> [Review] {
        dtos.map(map)
    }

    static func avatarURL(from path: String?) -> URL? {
        guard let path, !path.isEmpty else { return nil }

        if path.hasPrefix("/http://") || path.hasPrefix("/https://") {
            return URL(string: String(path.dropFirst()))
        }

        if path.hasPrefix("http://") || path.hasPrefix("https://") {
            return URL(string: path)
        }

        if path.hasPrefix("/") {
            return URL(string: "https://image.tmdb.org/t/p/w185\(path)")
        }

        return nil
    }

    private static func normalizedAuthor(_ author: String?) -> String {
        let trimmed = author?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmed.isEmpty ? "Anonymous" : trimmed
    }
}
