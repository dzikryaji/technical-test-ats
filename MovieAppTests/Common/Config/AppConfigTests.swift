import Foundation
import Testing
@testable import MovieApp

struct AppConfigTests {
    @Test
    func missingTokenProducesConfigurationErrorMessage() {
        let error = AppConfigurationError.missingAccessToken
        #expect(error.errorDescription == "Secrets.plist does not contain a valid TMDB_ACCESS_TOKEN.")
    }
}
