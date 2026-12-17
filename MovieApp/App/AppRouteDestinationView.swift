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
            // TEMPORARY: replaced when the movie detail screen is built
            ContentUnavailableView(
                "Movie details coming soon",
                systemImage: "film",
                description: Text("Details for movie \(movieID) are coming soon.")
            )
            .navigationTitle("Movie")
        }
    }
}

#Preview {
    AppRouteDestinationView(
        route: .movieList(genreID: 28, genreName: "Action"),
        dependencies: AppDependencies()
    )
}
