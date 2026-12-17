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
}
