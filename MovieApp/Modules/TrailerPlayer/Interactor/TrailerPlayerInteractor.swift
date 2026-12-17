import Foundation

protocol TrailerPlayerInteractorProtocol: Sendable {
    func trailer(movieID: Int) async throws -> Loaded<Video?>
}

struct TrailerPlayerInteractor: TrailerPlayerInteractorProtocol {
    private let repository: MovieRepository

    init(repository: MovieRepository) {
        self.repository = repository
    }

    func trailer(movieID: Int) async throws -> Loaded<Video?> {
        let loaded = try await repository.videos(movieID: movieID)
        return Loaded(value: Self.selectTrailer(from: loaded.value), isFromCache: loaded.isFromCache)
    }

    static func selectTrailer(from videos: [Video]) -> Video? {
        let youtubeTrailers = videos.filter {
            $0.site.caseInsensitiveCompare("YouTube") == .orderedSame
                && $0.type.caseInsensitiveCompare("Trailer") == .orderedSame
        }
        if let official = youtubeTrailers.first(where: \.official) {
            return official
        }
        return youtubeTrailers.first
    }
}
