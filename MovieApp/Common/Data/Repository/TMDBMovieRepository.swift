import Foundation

struct TMDBMovieRepository: MovieRepository {
    private let apiClient: APIClient
    private let cache: MovieCache
    private let now: @Sendable () -> Date

    init(
        apiClient: APIClient,
        cache: MovieCache,
        now: @escaping @Sendable () -> Date = { Date.now }
    ) {
        self.apiClient = apiClient
        self.cache = cache
        self.now = now
    }

    func genres() async throws -> Loaded<[Genre]> {
        let cached = try? await cache.genres()

        if let cached, CachePolicy.default.isFresh(fetchedAt: cached.fetchedAt, now: now()) {
            // A fresh cache hit is an online state, so the offline banner stays hidden.
            return Loaded(value: cached.genres, isFromCache: false)
        }

        do {
            let response: GenreResponseDTO = try await apiClient.get(TMDBEndpoint.genres.endpoint)
            let genres = GenreMapper.map(response.genres)
            try? await cache.saveGenres(genres, fetchedAt: now())
            return Loaded(value: genres, isFromCache: false)
        } catch {
            if let cached {
                return Loaded(value: cached.genres, isFromCache: true)
            }
            throw error
        }
    }
}
