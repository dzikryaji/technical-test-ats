import SwiftUI

struct AppRouteDestinationView: View {
    let route: AppRoute

    var body: some View {
        switch route {
        case let .movieList(_, genreName):
            // TEMPORARY: replaced when the movie list screen is built
            ContentUnavailableView(
                "Movies coming soon",
                systemImage: "film",
                description: Text("The movie list for \(genreName) is coming soon.")
            )
            .navigationTitle(genreName)
        }
    }
}

#Preview {
    AppRouteDestinationView(route: .movieList(genreID: 28, genreName: "Action"))
}
