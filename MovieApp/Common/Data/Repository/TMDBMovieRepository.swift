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

    func movies(genreID: Int, page: Int, forceRefresh: Bool) async throws -> Page<Movie> {
        let cached = try? await cache.movies(genreID: genreID, page: page)
        let policy = CachePolicy.default
        if let cached, !forceRefresh,
           policy.isFresh(fetchedAt: cached.fetchedAt, now: now(), timeToLive: policy.discoverTimeToLive) {
            return Page(
                items: cached.movies,
                page: page,
                totalPages: cached.totalPages,
                isFromCache: false
            )
        }

        do {
            let response: PagedResponseDTO<MovieDTO> = try await apiClient.get(
                TMDBEndpoint.discover(genreID: genreID, page: page).endpoint
            )
            let movies = MovieMapper.map(response.results)
            if forceRefresh && page == 1 {
                try? await cache.clearMoviePages(genreID: genreID)
            }
            try? await cache.saveMovies(
                movies,
                genreID: genreID,
                page: page,
                totalPages: response.totalPages,
                fetchedAt: now()
            )
            return Page(
                items: movies,
                page: response.page,
                totalPages: response.totalPages,
                isFromCache: false
            )
        } catch {
            if let cached {
                return Page(
                    items: cached.movies,
                    page: page,
                    totalPages: cached.totalPages,
                    isFromCache: true
                )
            }
            throw error
        }
    }

    func movieDetail(id: Int) async throws -> Loaded<MovieDetail> {
        let cached = try? await cache.movieDetail(id: id)

        if let cached,
           CachePolicy.default.isFresh(
               fetchedAt: cached.fetchedAt,
               now: now(),
               timeToLive: CachePolicy.default.detailTimeToLive
           ) {
            return Loaded(value: cached.detail, isFromCache: false)
        }

        do {
            let response: MovieDetailDTO = try await apiClient.get(
                TMDBEndpoint.movieDetail(id: id).endpoint
            )
            let detail = MovieDetailMapper.map(response)
            try? await cache.saveMovieDetail(detail, fetchedAt: now())
            return Loaded(value: detail, isFromCache: false)
        } catch {
            if let cached {
                return Loaded(value: cached.detail, isFromCache: true)
            }
            throw error
        }
    }

    func reviews(movieID: Int, page: Int) async throws -> Page<Review> {
        let cached = try? await cache.reviews(movieID: movieID, page: page)
        let policy = CachePolicy.default
        if let cached,
           policy.isFresh(fetchedAt: cached.fetchedAt, now: now(), timeToLive: policy.reviewTimeToLive) {
            return Page(
                items: cached.reviews,
                page: page,
                totalPages: cached.totalPages,
                isFromCache: false
            )
        }

        do {
            let response: PagedResponseDTO<ReviewDTO> = try await apiClient.get(
                TMDBEndpoint.reviews(movieID: movieID, page: page).endpoint
            )
            let reviews = ReviewMapper.map(response.results)
            try? await cache.saveReviews(
                reviews,
                movieID: movieID,
                page: page,
                totalPages: response.totalPages,
                fetchedAt: now()
            )
            return Page(
                items: reviews,
                page: response.page,
                totalPages: response.totalPages,
                isFromCache: false
            )
        } catch {
            if let cached {
                return Page(
                    items: cached.reviews,
                    page: page,
                    totalPages: cached.totalPages,
                    isFromCache: true
                )
            }
            throw error
        }
    }

    func videos(movieID: Int) async throws -> Loaded<[Video]> {
        let cached = try? await cache.videos(movieID: movieID)
        let policy = CachePolicy.default
        if let cached,
           policy.isFresh(fetchedAt: cached.fetchedAt, now: now(), timeToLive: policy.videoTimeToLive) {
            return Loaded(value: cached.videos, isFromCache: false)
        }

        do {
            let response: VideoResponseDTO = try await apiClient.get(
                TMDBEndpoint.videos(movieID: movieID).endpoint
            )
            let videos = VideoMapper.map(response.results)
            try? await cache.saveVideos(videos, movieID: movieID, fetchedAt: now())
            return Loaded(value: videos, isFromCache: false)
        } catch {
            if let cached {
                return Loaded(value: cached.videos, isFromCache: true)
            }
            throw error
        }
    }
}
