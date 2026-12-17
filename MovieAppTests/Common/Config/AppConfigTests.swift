import Foundation
import Testing
@testable import MovieApp

struct AppConfigTests {
    @Test
    func throwsWhenSecretsFileIsMissing() throws {
        let missingURL = FileManager.default.temporaryDirectory
            .appending(path: "missing-secrets-\(UUID().uuidString).plist")

        #expect(throws: AppConfigurationError.unreadableSecretsFile) {
            try AppConfig.load(contentsOf: missingURL)
        }
    }

    @Test
    func throwsWhenAccessTokenIsMissing() throws {
        try withPlist(["SOME_OTHER_KEY": "value"]) { url in
            #expect(throws: AppConfigurationError.missingAccessToken) {
                try AppConfig.load(contentsOf: url)
            }
        }
    }

    @Test
    func throwsWhenAccessTokenIsEmpty() throws {
        try withPlist(["TMDB_ACCESS_TOKEN": "   \n  "]) { url in
            #expect(throws: AppConfigurationError.missingAccessToken) {
                try AppConfig.load(contentsOf: url)
            }
        }
    }

    @Test
    func throwsWhenAccessTokenIsPlaceholder() throws {
        try withPlist(["TMDB_ACCESS_TOKEN": "PASTE_YOUR_TMDB_READ_ACCESS_TOKEN_HERE"]) { url in
            #expect(throws: AppConfigurationError.missingAccessToken) {
                try AppConfig.load(contentsOf: url)
            }
        }
    }

    @Test
    func loadsTrimmedToken() throws {
        try withPlist(["TMDB_ACCESS_TOKEN": "  token-value  "]) { url in
            let config = try AppConfig.load(contentsOf: url)

            #expect(config.accessToken == "token-value")
            #expect(config.baseURL.absoluteString == "https://api.themoviedb.org/3")
        }
    }

    @discardableResult
    private func withPlist<T>(
        _ dictionary: [String: String],
        _ body: (URL) throws -> T
    ) throws -> T {
        let url = FileManager.default.temporaryDirectory
            .appending(path: "app-config-test-\(UUID().uuidString).plist")
        let data = try PropertyListSerialization.data(fromPropertyList: dictionary, format: .xml, options: 0)
        try data.write(to: url, options: .atomic)
        defer { try? FileManager.default.removeItem(at: url) }
        return try body(url)
    }
}
