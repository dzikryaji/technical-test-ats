import Observation

@MainActor
@Observable
final class NavigationRouter {
    var path: [AppRoute] = []

    func push(_ route: AppRoute) {
        path.append(route)
    }
}
