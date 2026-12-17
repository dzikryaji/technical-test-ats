import Foundation

enum TMDBEndpoint: Sendable {
    case genres
    case discover(genreID: Int, page: Int)
    case movieDetail(id: Int)
    case reviews(movieID: Int, page: Int)
    case videos(movieID: Int)

    var endpoint: Endpoint {
        switch self {
        case .genres:
            Endpoint(
                path: "/genre/movie/list",
                queryItems: [URLQueryItem(name: "language", value: "en")]
            )
        case let .discover(genreID, page):
            Endpoint(
                path: "/discover/movie",
                queryItems: [
                    URLQueryItem(name: "with_genres", value: String(genreID)),
                    URLQueryItem(name: "page", value: String(page)),
                    URLQueryItem(name: "sort_by", value: "popularity.desc"),
                    URLQueryItem(name: "include_adult", value: "false"),
                    URLQueryItem(name: "language", value: "en-US"),
                ]
            )
        case let .movieDetail(id):
            Endpoint(
                path: "/movie/\(id)",
                queryItems: [URLQueryItem(name: "language", value: "en-US")]
            )
        case let .reviews(movieID, page):
            Endpoint(
                path: "/movie/\(movieID)/reviews",
                queryItems: [
                    URLQueryItem(name: "language", value: "en-US"),
                    URLQueryItem(name: "page", value: String(page)),
                ]
            )
        case let .videos(movieID):
            Endpoint(
                path: "/movie/\(movieID)/videos",
                queryItems: [URLQueryItem(name: "language", value: "en-US")]
            )
        }
    }
}
