import Foundation

@MainActor
protocol ReviewListRouterProtocol: Sendable {}

@MainActor
struct ReviewListRouter: ReviewListRouterProtocol {
    private let navigator: NavigationRouter

    init(navigator: NavigationRouter) {
        self.navigator = navigator
    }
}
