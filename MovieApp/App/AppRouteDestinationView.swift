import SwiftUI

struct AppRouteDestinationView: View {
    let route: AppRoute
    let dependencies: AppDependencies

    var body: some View {
        switch route {
        case let .movieList(genreID, genreName):
            if let repository = dependencies.repository {
                MovieListBuilder.build(
                    repository: repository,
                    navigator: dependencies.navigator,
                    genreID: genreID,
                    genreName: genreName
                )
            } else {
                ErrorStateView(
                    title: "Configuration required",
                    message: dependencies.configurationMessage ?? "Add a TMDB access token to Secrets.plist."
                )
            }
        case let .movieDetail(movieID):
            if let repository = dependencies.repository {
                MovieDetailBuilder.build(
                    repository: repository,
                    navigator: dependencies.navigator,
                    movieID: movieID
                )
            } else {
                ErrorStateView(
                    title: "Configuration required",
                    message: dependencies.configurationMessage ?? "Add a TMDB access token to Secrets.plist."
                )
            }
        case let .reviews(movieID):
            // TEMPORARY: replaced when the review list screen is built
            ContentUnavailableView(
                "Reviews coming soon",
                systemImage: "text.bubble",
                description: Text("Reviews for movie \(movieID) are coming soon.")
            )
            .navigationTitle("Reviews")
        }
    }
}

#Preview {
    AppRouteDestinationView(
        route: .movieList(genreID: 28, genreName: "Action"),
        dependencies: AppDependencies()
    )
}
