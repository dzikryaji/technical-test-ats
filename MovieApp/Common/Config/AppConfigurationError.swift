import Foundation

enum AppConfigurationError: LocalizedError, Equatable {
    case missingSecretsFile
    case unreadableSecretsFile
    case missingAccessToken
    case testingUnavailable

    var errorDescription: String? {
        switch self {
        case .missingSecretsFile:
            "Add Secrets.plist to the app target. Copy Secrets.example.plist and paste your TMDB Read Access Token."
        case .unreadableSecretsFile:
            "Secrets.plist could not be read. Check that it is a valid property list."
        case .missingAccessToken:
            "Secrets.plist does not contain a valid TMDB_ACCESS_TOKEN."
        case .testingUnavailable:
            "UI testing stubs are only available in Debug builds."
        }
    }
}
