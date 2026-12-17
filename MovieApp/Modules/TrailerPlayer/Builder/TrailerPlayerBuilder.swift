import Foundation

@MainActor
enum TrailerPlayerBuilder {
    static func build(item: TrailerSheetItem, openURL: @escaping @MainActor (URL) -> Void) -> TrailerPlayerView {
        let router = TrailerPlayerRouter(openURL: openURL)
        let presenter = TrailerPlayerPresenter(item: item, router: router)
        return TrailerPlayerView(presenter: presenter)
    }
}
