import Foundation
import Testing
@testable import MovieApp

@MainActor
struct GenreListPresenterDeallocationTests {
    @Test
    func presenterDeallocatesAfterRelease() async {
        weak var weakPresenter: GenreListPresenter?

        autoreleasepool {
            let presenter = GenreListPresenter(
                interactor: MockInteractor(result: .success(Loaded(value: [], isFromCache: false))),
                router: SpyRouter()
            )
            weakPresenter = presenter
        }

        #expect(weakPresenter == nil)
    }
}
