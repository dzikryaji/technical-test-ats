import Foundation

enum TMDBEndpoint: Sendable {
    case genres

    var endpoint: Endpoint {
        switch self {
        case .genres:
            Endpoint(
                path: "/genre/movie/list",
                queryItems: [URLQueryItem(name: "language", value: "en")]
            )
        }
    }
}
