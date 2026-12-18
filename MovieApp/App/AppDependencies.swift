import Foundation
import SwiftData

@MainActor
final class AppDependencies {
    let navigator: NavigationRouter
    let repository: MovieRepository?
    let configurationMessage: String?

    init() {
        let navigator = NavigationRouter()
        self.navigator = navigator
        URLCache.shared = URLCache(memoryCapacity: 50 * 1024 * 1024, diskCapacity: 200 * 1024 * 1024)

        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("-UITestingOpenReviews") {
            navigator.path = [
                .movieList(genreID: 28, genreName: "Action"),
                .movieDetail(movieID: 76341),
                .reviews(movieID: 76341),
            ]
        } else if arguments.contains("-UITestingOpenDetail") {
            navigator.path = [
                .movieList(genreID: 28, genreName: "Action"),
                .movieDetail(movieID: 76341),
            ]
        }
        let isUITesting = arguments.contains("-UITesting")
        let isUITestingOffline = arguments.contains("-UITestingOffline")
        let isSuccessThenFailure = arguments.contains("-UITestingSuccessThenFailure")
        let isFailureThenSuccess = arguments.contains("-UITestingFailureThenSuccess")
        let isMovieListFailure = arguments.contains("-UITestingMovieListFailure")
        let isMovieListFailFirst = arguments.contains("-UITestingMovieListFailFirst")
        let isMovieDetailFailure = arguments.contains("-UITestingMovieDetailFailure")
        let isReviewListFailure = arguments.contains("-UITestingReviewListFailure")
        let isTrailerMissing = arguments.contains("-UITestingTrailerMissing")
        let isSlowNetwork = arguments.contains("-UITestingSlowNetwork")
        let isTesting = isUITesting || isUITestingOffline || isSuccessThenFailure
            || isFailureThenSuccess || isMovieListFailure || isMovieListFailFirst || isMovieDetailFailure || isReviewListFailure || isTrailerMissing || isSlowNetwork

        do {
            let container = try Self.makeContainer(inMemory: isTesting)
            let cache = SwiftDataMovieCache(modelContainer: container)
            let evictionDate = Date.now.addingTimeInterval(-30 * 24 * 60 * 60)
            Task { try? await cache.evictExpired(before: evictionDate) }

            if isUITestingOffline {
                Self.seedOfflineCache(in: container)
            }

            let apiClient = try Self.makeAPIClient(
                isUITesting: isUITesting,
                isUITestingOffline: isUITestingOffline,
                isSuccessThenFailure: isSuccessThenFailure,
                isFailureThenSuccess: isFailureThenSuccess,
                isMovieListFailure: isMovieListFailure,
                isMovieListFailFirst: isMovieListFailFirst,
                isMovieDetailFailure: isMovieDetailFailure,
                isReviewListFailure: isReviewListFailure,
                isTrailerMissing: isTrailerMissing,
                isSlowNetwork: isSlowNetwork
            )
            repository = TMDBMovieRepository(apiClient: apiClient, cache: cache)
            configurationMessage = nil
        } catch {
            repository = nil
            configurationMessage = Self.configurationMessage(for: error)
        }
    }

    private static func makeAPIClient(
        isUITesting: Bool,
        isUITestingOffline: Bool,
        isSuccessThenFailure: Bool,
        isFailureThenSuccess: Bool,
        isMovieListFailure: Bool,
        isMovieListFailFirst: Bool,
        isMovieDetailFailure: Bool,
        isReviewListFailure: Bool,
        isTrailerMissing: Bool,
        isSlowNetwork: Bool
    ) throws -> APIClient {
        if isUITesting || isUITestingOffline || isSuccessThenFailure || isFailureThenSuccess
            || isMovieListFailure || isMovieListFailFirst || isMovieDetailFailure || isReviewListFailure || isTrailerMissing || isSlowNetwork {
#if DEBUG
            let mode: StubAPIClient.Mode
            if isUITestingOffline {
                mode = .offline
            } else if isMovieListFailure {
                mode = .movieListFailure
            } else if isMovieListFailFirst {
                mode = .movieListFailFirst
            } else if isMovieDetailFailure {
                mode = .movieDetailFailure
            } else if isReviewListFailure {
                mode = .reviewListFailure
            } else if isTrailerMissing {
                mode = .trailerMissing
            } else if isFailureThenSuccess {
                mode = .failureThenSuccess
            } else if isSuccessThenFailure {
                mode = .successThenFailure
            } else {
                mode = .online
            }
            return StubAPIClient(mode: mode, delayNanoseconds: isSlowNetwork ? 500_000_000 : 0)
#else
            throw AppConfigurationError.testingUnavailable
#endif
        }

        let configuration = try AppConfig.load()
        let sessionConfiguration = URLSessionConfiguration.default
        sessionConfiguration.timeoutIntervalForRequest = 15
        let session = URLSession(configuration: sessionConfiguration)
        return URLSessionAPIClient(
            baseURL: configuration.baseURL,
            accessToken: configuration.accessToken,
            session: session
        )
    }

    private static func makeContainer(inMemory: Bool) throws -> ModelContainer {
        let schema = Schema([
            CachedGenre.self,
            CachedMovie.self,
            CachedPageRecord.self,
            CachedMovieDetail.self,
            CachedReview.self,
            CachedReviewPageRecord.self,
            CachedVideoList.self,
        ])

        let configuration: ModelConfiguration
        if inMemory {
            configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        } else {
            let directory = URL.applicationSupportDirectory
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            configuration = ModelConfiguration(
                schema: schema,
                url: directory.appending(path: "MovieApp.store")
            )
        }

        return try ModelContainer(for: schema, configurations: [configuration])
    }

#if DEBUG
    @MainActor
    private static func seedOfflineCache(in container: ModelContainer) {
        let context = container.mainContext
        let fetchedAt = Date.now.addingTimeInterval(-8 * 24 * 60 * 60)
        let genres = [
            Genre(id: 28, name: "Action"),
            Genre(id: 35, name: "Comedy"),
            Genre(id: 18, name: "Drama"),
        ]

        for genre in genres {
            context.insert(CachedGenre(id: genre.id, name: genre.name, fetchedAt: fetchedAt))
        }

        let movies = [
            Movie(
                id: 76341,
                title: "Mad Max: Fury Road",
                posterPath: nil,
                releaseDate: "2015-05-15",
                voteAverage: 7.9,
                overview: "An apocalyptic story of survival."
            ),
            Movie(
                id: 157336,
                title: "Interstellar",
                posterPath: nil,
                releaseDate: "2014-11-05",
                voteAverage: 8.2,
                overview: "A team travels beyond the galaxy."
            ),
        ]
        for movie in movies {
            context.insert(CachedMovie(movie: movie, fetchedAt: fetchedAt))
        }
        context.insert(
            CachedPageRecord(
                key: CachedPageRecord.key(genreID: 28, page: 1),
                genreID: 28,
                movieIDs: movies.map(\.id),
                totalPages: 1,
                fetchedAt: fetchedAt
            )
        )

        let detail = MovieDetail(
            id: 76341,
            title: "Mad Max: Fury Road",
            posterPath: nil,
            backdropPath: nil,
            tagline: "What a lovely day.",
            voteAverage: 7.9,
            releaseDate: "2015-05-15",
            runtime: 120,
            genres: [Genre(id: 28, name: "Action")],
            overview: "An apocalyptic story of survival."
        )
        context.insert(CachedMovieDetail(detail: detail, fetchedAt: fetchedAt))

        let review = Review(
            id: "5b1c13b9c3a36848f2026384",
            author: "Goddard",
            content: "Pretty awesome movie. It shows what one crazy person can convince other crazy people to do.",
            avatarURL: nil,
            createdAt: "2018-06-09T17:51:53.359Z"
        )
        context.insert(CachedReview(review: review, fetchedAt: fetchedAt))
        context.insert(
            CachedReviewPageRecord(
                key: CachedReviewPageRecord.key(movieID: 76341, page: 1),
                movieID: 76341,
                reviewIDs: [review.id],
                totalPages: 1,
                fetchedAt: fetchedAt
            )
        )

        let video = Video(
            id: "video-1",
            name: "Official Trailer",
            key: "hEJnMQG9ev8",
            site: "YouTube",
            type: "Trailer",
            official: true
        )
        context.insert(CachedVideoList(movieID: 76341, videos: [video], fetchedAt: fetchedAt))

        try? context.save()
    }
#endif

    private static func configurationMessage(for error: Error) -> String {
        if let configurationError = error as? AppConfigurationError {
            return configurationError.errorDescription ?? "The app is not configured."
        }
        return "The local cache could not be started. Restart the app and try again."
    }
}
