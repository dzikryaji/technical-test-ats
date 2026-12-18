import Foundation
import Testing
@testable import MovieApp

struct PaginationTrackerTests {
    private let first = Movie(
        id: 1,
        title: "First",
        posterPath: nil,
        releaseDate: "2020-01-01",
        voteAverage: 7,
        overview: ""
    )
    private let second = Movie(
        id: 2,
        title: "Second",
        posterPath: nil,
        releaseDate: "2020-01-02",
        voteAverage: 8,
        overview: ""
    )

    @Test
    func beginsAtFirstPageAndShowsNoFooter() {
        var tracker = PaginationTracker<Movie>()

        #expect(tracker.nextPage == 1)
        #expect(tracker.items.isEmpty)
        #expect(tracker.footer == .none)
        let began = tracker.begin()
        #expect(began)
        #expect(tracker.isLoading)
        #expect(tracker.footer == .loading)
    }

    @Test
    func finishAppendsItemsAndAdvancesThePage() {
        var tracker = PaginationTracker<Movie>()
        let began = tracker.begin()
        #expect(began)

        tracker.finish(Page(items: [first], page: 1, totalPages: 3, isFromCache: false))

        #expect(tracker.items == [first])
        #expect(tracker.nextPage == 2)
        #expect(tracker.totalPages == 3)
        #expect(tracker.footer == .none)
    }

    @Test
    func duplicateItemsAreIgnored() {
        var tracker = PaginationTracker<Movie>()
        let firstBegin = tracker.begin()
        #expect(firstBegin)
        tracker.finish(Page(items: [first], page: 1, totalPages: 3, isFromCache: false))
        let secondBegin = tracker.begin()
        #expect(secondBegin)

        tracker.finish(Page(items: [first, second], page: 2, totalPages: 3, isFromCache: false))

        #expect(tracker.items == [first, second])
    }

    @Test
    func inFlightBeginIsRejected() {
        var tracker = PaginationTracker<Movie>()
        let began = tracker.begin()
        #expect(began)

        let secondBegin = tracker.begin()
        #expect(!secondBegin)
    }

    @Test
    func finishedTrackerRejectsMorePages() {
        var tracker = PaginationTracker<Movie>()
        let began = tracker.begin()
        #expect(began)
        tracker.finish(Page(items: [first], page: 1, totalPages: 1, isFromCache: false))

        #expect(tracker.isFinished)
        #expect(tracker.footer == .end)
        let secondBegin = tracker.begin()
        #expect(!secondBegin)
    }

    @Test
    func capsTotalPagesAtFiveHundred() {
        var tracker = PaginationTracker<Movie>()
        tracker.finish(Page(items: [first], page: 1, totalPages: 900, isFromCache: false))

        #expect(tracker.totalPages == 500)
    }

    @Test
    func failureKeepsItemsAndShowsRetryFooter() {
        var tracker = PaginationTracker<Movie>()
        tracker.finish(Page(items: [first], page: 1, totalPages: 2, isFromCache: false))
        let began = tracker.begin()
        #expect(began)

        tracker.fail()

        #expect(tracker.items == [first])
        #expect(tracker.nextPage == 2)
        #expect(tracker.footer == .retry)
    }

    @Test
    func resetRestoresInitialState() {
        var tracker = PaginationTracker<Movie>()
        tracker.finish(Page(items: [first], page: 1, totalPages: 2, isFromCache: false))

        tracker.reset()

        #expect(tracker.items.isEmpty)
        #expect(tracker.nextPage == 1)
        #expect(tracker.totalPages == 0)
        #expect(!tracker.isLoading)
        #expect(tracker.footer == .none)
    }

    @Test
    func shouldLoadMoreIsTrueInsideThreshold() {
        var tracker = PaginationTracker<Movie>()
        let items = (1...10).map {
            Movie(id: $0, title: "\($0)", posterPath: nil, releaseDate: "2020-01-01", voteAverage: 7, overview: "")
        }
        _ = tracker.begin()
        tracker.finish(Page(items: items, page: 1, totalPages: 2, isFromCache: false))

        #expect(tracker.shouldLoadMore(after: 6) == true)
        #expect(tracker.shouldLoadMore(after: 10) == true)
    }

    @Test
    func shouldLoadMoreIsFalseOutsideThreshold() {
        var tracker = PaginationTracker<Movie>()
        let items = (1...10).map {
            Movie(id: $0, title: "\($0)", posterPath: nil, releaseDate: "2020-01-01", voteAverage: 7, overview: "")
        }
        _ = tracker.begin()
        tracker.finish(Page(items: items, page: 1, totalPages: 2, isFromCache: false))

        #expect(tracker.shouldLoadMore(after: 1) == false)
        #expect(tracker.shouldLoadMore(after: 5) == false)
    }

    @Test
    func shouldLoadMoreIsFalseWhileLoading() {
        var tracker = PaginationTracker<Movie>()
        let items = (1...10).map {
            Movie(id: $0, title: "\($0)", posterPath: nil, releaseDate: "2020-01-01", voteAverage: 7, overview: "")
        }
        _ = tracker.begin()
        tracker.finish(Page(items: items, page: 1, totalPages: 2, isFromCache: false))
        _ = tracker.begin()

        #expect(tracker.shouldLoadMore(after: 10) == false)
    }

    @Test
    func shouldLoadMoreIsFalseWhenFinished() {
        var tracker = PaginationTracker<Movie>()
        _ = tracker.begin()
        tracker.finish(Page(items: [first], page: 1, totalPages: 1, isFromCache: false))

        #expect(tracker.shouldLoadMore(after: 1) == false)
    }

    @Test
    func shouldLoadMoreIsFalseAfterFailureUntilReset() {
        var tracker = PaginationTracker<Movie>()
        let items = (1...10).map {
            Movie(id: $0, title: "\($0)", posterPath: nil, releaseDate: "2020-01-01", voteAverage: 7, overview: "")
        }
        _ = tracker.begin()
        tracker.finish(Page(items: items, page: 1, totalPages: 2, isFromCache: false))
        _ = tracker.begin()
        tracker.fail()

        #expect(tracker.footer == .retry)
        #expect(tracker.shouldLoadMore(after: 10) == false)
    }

    @Test
    func shouldLoadMoreWorksForShortList() {
        var tracker = PaginationTracker<Movie>()
        _ = tracker.begin()
        tracker.finish(Page(items: [first, second], page: 1, totalPages: 2, isFromCache: false))

        #expect(tracker.shouldLoadMore(after: 1) == true)
        #expect(tracker.shouldLoadMore(after: 2) == true)
    }

    @Test
    func cancelLoadClearsLoadingWithoutFailure() {
        var tracker = PaginationTracker<Movie>()
        _ = tracker.begin()
        tracker.finish(Page(items: [first], page: 1, totalPages: 2, isFromCache: false))
        _ = tracker.begin()
        tracker.cancelLoad()

        #expect(tracker.isLoading == false)
        #expect(tracker.footer == .none)
        #expect(tracker.nextPage == 2)
    }
}
