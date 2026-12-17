import Foundation

@MainActor
protocol TrailerPlayerRouterProtocol: Sendable {
    func openYouTube(_ url: URL)
}

@MainActor
struct TrailerPlayerRouter: TrailerPlayerRouterProtocol {
    private let openURL: @MainActor (URL) -> Void

    init(openURL: @escaping @MainActor (URL) -> Void) {
        self.openURL = openURL
    }

    func openYouTube(_ url: URL) {
        openURL(url)
    }
}
