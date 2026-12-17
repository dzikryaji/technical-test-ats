import Observation

@MainActor
@Observable
final class NavigationRouter {
    var path: [AppRoute] = []
    var trailer: TrailerSheetItem?

    func push(_ route: AppRoute) {
        path.append(route)
    }

    func presentTrailer(_ item: TrailerSheetItem) {
        trailer = item
    }
}
