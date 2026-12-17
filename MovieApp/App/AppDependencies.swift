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
        let isUITesting = arguments.contains("-UITesting")
        let isUITestingOffline = arguments.contains("-UITestingOffline")
        let isSuccessThenFailure = arguments.contains("-UITestingSuccessThenFailure")
        let isFailureThenSuccess = arguments.contains("-UITestingFailureThenSuccess")
        let isTesting = isUITesting || isUITestingOffline || isSuccessThenFailure || isFailureThenSuccess

        do {
            let container = try Self.makeContainer(inMemory: isTesting)
            let cache = SwiftDataMovieCache(modelContainer: container)

            if isUITestingOffline {
                Self.seedOfflineCache(in: container)
            }

            let apiClient = try Self.makeAPIClient(
                isUITesting: isUITesting,
                isUITestingOffline: isUITestingOffline,
                isSuccessThenFailure: isSuccessThenFailure,
                isFailureThenSuccess: isFailureThenSuccess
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
        isFailureThenSuccess: Bool
    ) throws -> APIClient {
        if isUITesting || isUITestingOffline || isSuccessThenFailure || isFailureThenSuccess {
#if DEBUG
            let mode: StubAPIClient.Mode
            if isUITestingOffline {
                mode = .offline
            } else if isFailureThenSuccess {
                mode = .failureThenSuccess
            } else if isSuccessThenFailure {
                mode = .successThenFailure
            } else {
                mode = .online
            }
            return StubAPIClient(mode: mode)
#else
            throw AppConfigurationError.testingUnavailable
#endif
        }

        let configuration = try AppConfig.load()
        return URLSessionAPIClient(
            baseURL: configuration.baseURL,
            accessToken: configuration.accessToken
        )
    }

    private static func makeContainer(inMemory: Bool) throws -> ModelContainer {
        let schema = Schema([CachedGenre.self])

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
