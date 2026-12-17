import Foundation
import Testing
@testable import MovieApp

@MainActor
struct TrailerPlayerPresenterDeallocationTests {
    @Test
    func presenterDeallocatesAfterRelease() async {
        weak var weakPresenter: TrailerPlayerPresenter?

        autoreleasepool {
            let presenter = TrailerPlayerPresenter(
                item: TrailerSheetItem(id: "1", name: "Trailer", key: "abc"),
                router: SpyTrailerPlayerRouter()
            )
            weakPresenter = presenter
        }

        #expect(weakPresenter == nil)
    }
}
