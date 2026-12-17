import Foundation

struct AppConfig: Sendable {
    let accessToken: String
    let baseURL: URL

    static func load() throws -> AppConfig {
        guard let url = Bundle.main.url(forResource: "Secrets", withExtension: "plist") else {
            throw AppConfigurationError.missingSecretsFile
        }

        return try load(contentsOf: url)
    }

    static func load(contentsOf url: URL) throws -> AppConfig {
        let data: Data

        do {
            data = try Data(contentsOf: url)
        } catch {
            throw AppConfigurationError.unreadableSecretsFile
        }

        guard
            let plist = try? PropertyListSerialization.propertyList(
                from: data,
                options: [],
                format: nil
            ) as? [String: Any],
            let token = plist["TMDB_ACCESS_TOKEN"] as? String
        else {
            throw AppConfigurationError.missingAccessToken
        }

        let trimmedToken = token.trimmingCharacters(in: .whitespacesAndNewlines)

        guard
            !trimmedToken.isEmpty,
            trimmedToken != "PASTE_YOUR_TMDB_READ_ACCESS_TOKEN_HERE"
        else {
            throw AppConfigurationError.missingAccessToken
        }

        return AppConfig(accessToken: trimmedToken, baseURL: Self.tmdbBaseURL)
    }

    private static let tmdbBaseURL: URL = {
        guard let url = URL(string: "https://api.themoviedb.org/3") else {
            fatalError("Hardcoded TMDB base URL is invalid")
        }
        return url
    }()
}
