import Foundation
@testable import MovieApp

actor MockAPIClient: APIClient {
    private let result: Result<Any, Error>
    private var endpoints: [Endpoint] = []

    init(result: Result<Any, Error>) {
        self.result = result
    }

    func get<T: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> T {
        endpoints.append(endpoint)

        switch result {
        case let .success(value):
            guard let typed = value as? T else {
                throw NetworkError.decodingFailed
            }
            return typed
        case let .failure(error):
            throw error
        }
    }

    func requestCount() -> Int {
        endpoints.count
    }
}

actor MockMovieCache: MovieCache {
    private var stored: CachedGenres?
    private var saves: [CachedGenres] = []
    private var saveError: Error?
    private var moviePages: [String: CachedMovies] = [:]
    private var movieSaves: [CachedMovies] = []
    private var clearedGenreIDs: [Int] = []
    private var cachedDetail: CachedDetail?
    private var detailSaves: [MovieDetail] = []
    private var reviewPages: [String: CachedReviews] = [:]
    private var reviewSaves: [CachedReviews] = []
    private var cachedVideos: [Int: CachedVideos] = [:]
    private var videoSaves: [[Video]] = []

    init(
        cached: CachedGenres? = nil,
        cachedMovies: CachedMovies? = nil,
        cachedGenreID: Int = 28,
        cachedPage: Int = 1,
        cachedDetail: CachedDetail? = nil
    ) {
        stored = cached
        if let cachedMovies {
            moviePages[CachedPageRecord.key(genreID: cachedGenreID, page: cachedPage)] = cachedMovies
        }
        self.cachedDetail = cachedDetail
    }

    func setSaveError(_ error: Error?) {
        saveError = error
    }

    func genres() async throws -> CachedGenres? {
        stored
    }

    func saveGenres(_ genres: [Genre], fetchedAt: Date) async throws {
        if let saveError {
            throw saveError
        }

        let record = CachedGenres(genres: genres, fetchedAt: fetchedAt)
        stored = record
        saves.append(record)
    }

    func movies(genreID: Int, page: Int) async throws -> CachedMovies? {
        moviePages[CachedPageRecord.key(genreID: genreID, page: page)]
    }

    func saveMovies(
        _ movies: [Movie],
        genreID: Int,
        page: Int,
        totalPages: Int,
        fetchedAt: Date
    ) async throws {
        if let saveError {
            throw saveError
        }

        let record = CachedMovies(movies: movies, totalPages: totalPages, fetchedAt: fetchedAt)
        moviePages[CachedPageRecord.key(genreID: genreID, page: page)] = record
        movieSaves.append(record)
    }

    func clearMoviePages(genreID: Int) async throws {
        clearedGenreIDs.append(genreID)
        let prefix = "discover:\(genreID):"
        moviePages = moviePages.filter { !$0.key.hasPrefix(prefix) }
    }

    func savedRecords() -> [CachedGenres] {
        saves
    }

    func savedMoviePages() -> [CachedMovies] {
        movieSaves
    }

    func clearedGenres() -> [Int] {
        clearedGenreIDs
    }

    func movieDetail(id: Int) async throws -> CachedDetail? {
        guard cachedDetail?.detail.id == id else { return nil }
        return cachedDetail
    }

    func saveMovieDetail(_ detail: MovieDetail, fetchedAt: Date) async throws {
        if let saveError {
            throw saveError
        }

        cachedDetail = CachedDetail(detail: detail, fetchedAt: fetchedAt)
        detailSaves.append(detail)
    }

    func savedMovieDetails() -> [MovieDetail] {
        detailSaves
    }

    func reviews(movieID: Int, page: Int) async throws -> CachedReviews? {
        reviewPages[CachedReviewPageRecord.key(movieID: movieID, page: page)]
    }

    func saveReviews(
        _ reviews: [Review],
        movieID: Int,
        page: Int,
        totalPages: Int,
        fetchedAt: Date
    ) async throws {
        if let saveError {
            throw saveError
        }

        let record = CachedReviews(reviews: reviews, totalPages: totalPages, fetchedAt: fetchedAt)
        reviewPages[CachedReviewPageRecord.key(movieID: movieID, page: page)] = record
        reviewSaves.append(record)
    }

    func savedReviewPages() -> [CachedReviews] {
        reviewSaves
    }

    func videos(movieID: Int) async throws -> CachedVideos? {
        cachedVideos[movieID]
    }

    func saveVideos(_ videos: [Video], movieID: Int, fetchedAt: Date) async throws {
        if let saveError {
            throw saveError
        }
        cachedVideos[movieID] = CachedVideos(videos: videos, fetchedAt: fetchedAt)
        videoSaves.append(videos)
    }

    func savedVideos() -> [[Video]] {
        videoSaves
    }

    func evictExpired(before date: Date) async throws {}
}

actor MockInteractor: GenreListInteractorProtocol {
    private var results: [Result<Loaded<[Genre]>, Error>]
    private var count = 0

    init(result: Result<Loaded<[Genre]>, Error>) {
        results = [result]
    }

    init(results: [Result<Loaded<[Genre]>, Error>]) {
        precondition(!results.isEmpty)
        self.results = results
    }

    func fetchGenres() async throws -> Loaded<[Genre]> {
        count += 1
        let result = results.count == 1 ? results[0] : results.removeFirst()
        return try result.get()
    }

    func fetchCount() -> Int {
        count
    }
}

@MainActor
final class SpyRouter: GenreListRouterProtocol {
    private(set) var shownRoutes: [(genreID: Int, genreName: String)] = []
    var onShow: ((Int, String) -> Void)?

    func showMovieList(genreID: Int, genreName: String) {
        shownRoutes.append((genreID: genreID, genreName: genreName))
        onShow?(genreID, genreName)
    }
}

actor MockMovieListInteractor: MovieListInteractorProtocol {
    private var results: [Result<Page<Movie>, Error>]
    private var requests: [(genreID: Int, page: Int, forceRefresh: Bool)] = []

    init(results: [Result<Page<Movie>, Error>]) {
        precondition(!results.isEmpty)
        self.results = results
    }

    func movies(genreID: Int, page: Int, forceRefresh: Bool) async throws -> Page<Movie> {
        requests.append((genreID: genreID, page: page, forceRefresh: forceRefresh))
        let result = results.count == 1 ? results[0] : results.removeFirst()
        return try result.get()
    }

    func callCount() -> Int {
        requests.count
    }

    func request(at index: Int) -> (genreID: Int, page: Int, forceRefresh: Bool)? {
        guard requests.indices.contains(index) else { return nil }
        return requests[index]
    }
}

@MainActor
final class SpyMovieListRouter: MovieListRouterProtocol {
    private(set) var shownMovieIDs: [Int] = []

    func showMovieDetail(movieID: Int) {
        shownMovieIDs.append(movieID)
    }
}

actor MockMovieDetailInteractor: MovieDetailInteractorProtocol {
    private var results: [Result<Loaded<MovieDetail>, Error>]
    private var trailerResults: [Result<Loaded<Video?>, Error>]
    private var count = 0

    init(
        results: [Result<Loaded<MovieDetail>, Error>],
        trailerResults: [Result<Loaded<Video?>, Error>] = [.success(Loaded(value: nil, isFromCache: false))]
    ) {
        precondition(!results.isEmpty)
        precondition(!trailerResults.isEmpty)
        self.results = results
        self.trailerResults = trailerResults
    }

    func detail(id: Int) async throws -> Loaded<MovieDetail> {
        count += 1
        let result = results.count == 1 ? results[0] : results.removeFirst()
        return try result.get()
    }

    func trailer(movieID: Int) async throws -> Loaded<Video?> {
        let result = trailerResults.count == 1 ? trailerResults[0] : trailerResults.removeFirst()
        return try result.get()
    }

    func callCount() -> Int {
        count
    }
}

@MainActor
final class SpyMovieDetailRouter: MovieDetailRouterProtocol {
    private(set) var shownReviewMovieIDs: [Int] = []
    private(set) var shownTrailers: [TrailerSheetItem] = []

    func showReviews(movieID: Int) {
        shownReviewMovieIDs.append(movieID)
    }

    func showTrailer(_ item: TrailerSheetItem) {
        shownTrailers.append(item)
    }
}

actor MockReviewListInteractor: ReviewListInteractorProtocol {
    private var results: [Result<Page<Review>, Error>]
    private var count = 0

    init(results: [Result<Page<Review>, Error>]) {
        precondition(!results.isEmpty)
        self.results = results
    }

    func reviews(movieID: Int, page: Int) async throws -> Page<Review> {
        count += 1
        let result = results.count == 1 ? results[0] : results.removeFirst()
        return try result.get()
    }

    func callCount() -> Int {
        count
    }
}


@MainActor
final class SpyReviewListRouter: ReviewListRouterProtocol {}


@MainActor
final class SpyTrailerPlayerRouter: TrailerPlayerRouterProtocol {
    private(set) var openedURLs: [URL] = []

    func openYouTube(_ url: URL) {
        openedURLs.append(url)
    }
}

actor StubMovieRepository: MovieRepository {
    private var genresResult: Result<Loaded<[Genre]>, Error> = .success(Loaded(value: [], isFromCache: false))
    private var moviesResult: Result<Page<Movie>, Error> = .success(Page(items: [], page: 1, totalPages: 0, isFromCache: false))
    private var detailResult: Result<Loaded<MovieDetail>, Error> = .failure(NetworkError.notFound)
    private var reviewsResult: Result<Page<Review>, Error> = .success(Page(items: [], page: 1, totalPages: 0, isFromCache: false))
    private var videosResult: Result<Loaded<[Video]>, Error> = .success(Loaded(value: [], isFromCache: false))
    private var lastMoviesCall: (Int, Int, Bool)?
    private var lastReviewsCall: (Int, Int)?

    func setMoviesResult(_ result: Result<Page<Movie>, Error>) { moviesResult = result }
    func setDetailResult(_ result: Result<Loaded<MovieDetail>, Error>) { detailResult = result }
    func setReviewsResult(_ result: Result<Page<Review>, Error>) { reviewsResult = result }
    func setVideosResult(_ result: Result<Loaded<[Video]>, Error>) { videosResult = result }
    func moviesCall() -> (Int, Int, Bool)? { lastMoviesCall }
    func reviewsCall() -> (Int, Int)? { lastReviewsCall }

    func genres() async throws -> Loaded<[Genre]> { try genresResult.get() }
    func movies(genreID: Int, page: Int, forceRefresh: Bool) async throws -> Page<Movie> {
        lastMoviesCall = (genreID, page, forceRefresh)
        return try moviesResult.get()
    }
    func movieDetail(id: Int) async throws -> Loaded<MovieDetail> { try detailResult.get() }
    func reviews(movieID: Int, page: Int) async throws -> Page<Review> {
        lastReviewsCall = (movieID, page)
        return try reviewsResult.get()
    }
    func videos(movieID: Int) async throws -> Loaded<[Video]> { try videosResult.get() }
}
