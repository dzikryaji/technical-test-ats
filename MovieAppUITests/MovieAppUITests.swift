import XCTest

final class MovieAppUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testGenreListShowsGenres() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITesting"]
        app.launch()

        XCTAssertTrue(app.buttons["Action"].waitForExistence(timeout: 4))
        XCTAssertTrue(app.buttons["Comedy"].exists)
        XCTAssertTrue(app.buttons["Drama"].exists)
    }

    @MainActor
    func testTappingGenreShowsMovieList() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITesting"]
        app.launch()

        let action = app.buttons["Action"]
        XCTAssertTrue(action.waitForExistence(timeout: 4))
        action.tap()

        XCTAssertTrue(app.staticTexts["Mad Max: Fury Road"].waitForExistence(timeout: 4))
        XCTAssertTrue(app.staticTexts["Interstellar"].exists)
    }

    @MainActor
    func testGenreListKeepsStateAfterNavigationReturn() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITesting"]
        app.launch()

        let action = app.buttons["Action"]
        XCTAssertTrue(action.waitForExistence(timeout: 4))
        action.tap()

        app.navigationBars.buttons.firstMatch.tap()

        XCTAssertTrue(action.waitForExistence(timeout: 4))
        XCTAssertFalse(app.staticTexts["The server is unavailable. Please try again later."].exists)
    }

    @MainActor
    func testGenreListShowsErrorAndRetries() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestingFailureThenSuccess"]
        app.launch()

        XCTAssertTrue(
            app.staticTexts["The server is unavailable. Please try again later."]
                .waitForExistence(timeout: 4)
        )

        app.buttons["Try again"].tap()

        XCTAssertTrue(app.buttons["Action"].waitForExistence(timeout: 4))
    }

    @MainActor
    func testOfflineGenreListShowsBanner() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestingOffline"]
        app.launch()

        XCTAssertTrue(app.staticTexts["Showing saved data. Connect to refresh."].waitForExistence(timeout: 4))
        XCTAssertTrue(app.buttons["Action"].exists)
    }

    @MainActor
    func testMovieListShowsErrorWhenDiscoverFails() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestingMovieListFailure"]
        app.launch()

        let action = app.buttons["Action"]
        XCTAssertTrue(action.waitForExistence(timeout: 4))
        action.tap()

        XCTAssertTrue(
            app.staticTexts["The server is unavailable. Please try again later."]
                .waitForExistence(timeout: 4)
        )
    }

    @MainActor
    func testMovieListRetryShowsMovies() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestingMovieListFailFirst"]
        app.launch()

        let action = app.buttons["Action"]
        XCTAssertTrue(action.waitForExistence(timeout: 4))
        action.tap()

        XCTAssertTrue(
            app.staticTexts["The server is unavailable. Please try again later."]
                .waitForExistence(timeout: 4)
        )

        app.buttons["Try again"].tap()

        XCTAssertTrue(app.staticTexts["Mad Max: Fury Road"].waitForExistence(timeout: 4))
    }

    @MainActor
    func testOfflineMovieListShowsBanner() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestingOffline"]
        app.launch()

        let action = app.buttons["Action"]
        XCTAssertTrue(action.waitForExistence(timeout: 4))
        action.tap()

        XCTAssertTrue(app.staticTexts["Showing saved data. Connect to refresh."].waitForExistence(timeout: 4))
        XCTAssertTrue(app.staticTexts["Mad Max: Fury Road"].exists)
    }

    @MainActor
    func testTappingMovieShowsDetail() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITesting"]
        app.launch()

        let action = app.buttons["Action"]
        XCTAssertTrue(action.waitForExistence(timeout: 4))
        action.tap()

        let movie = app.staticTexts["Mad Max: Fury Road"]
        XCTAssertTrue(movie.waitForExistence(timeout: 4))
        movie.tap()

        XCTAssertTrue(app.staticTexts["What a lovely day."].waitForExistence(timeout: 4))
        XCTAssertTrue(app.staticTexts["2015"].exists)
        XCTAssertTrue(app.staticTexts["2h"].exists)
    }

    @MainActor
    func testMovieDetailShowsErrorWhenRequestFails() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestingMovieDetailFailure"]
        app.launch()

        let action = app.buttons["Action"]
        XCTAssertTrue(action.waitForExistence(timeout: 4))
        action.tap()

        let movie = app.staticTexts["Mad Max: Fury Road"]
        XCTAssertTrue(movie.waitForExistence(timeout: 4))
        movie.tap()

        XCTAssertTrue(
            app.staticTexts["The server is unavailable. Please try again later."]
                .waitForExistence(timeout: 4)
        )
    }

    @MainActor
    func testOfflineMovieDetailShowsBanner() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestingOffline"]
        app.launch()

        let action = app.buttons["Action"]
        XCTAssertTrue(action.waitForExistence(timeout: 4))
        action.tap()

        let movie = app.staticTexts["Mad Max: Fury Road"]
        XCTAssertTrue(movie.waitForExistence(timeout: 4))
        movie.tap()

        XCTAssertTrue(app.staticTexts["Showing saved data. Connect to refresh."].waitForExistence(timeout: 4))
        XCTAssertTrue(app.staticTexts["An apocalyptic story of survival."].exists)
    }

    @MainActor
    func testMovieDetailShowsReviews() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITesting", "-UITestingOpenReviews"]
        app.launch()

        let showMore = app.buttons["Show more"]
        XCTAssertTrue(showMore.waitForExistence(timeout: 4))
        showMore.tap()
        XCTAssertTrue(app.buttons["Show less"].waitForExistence(timeout: 2))
    }

    @MainActor
    func testReviewListShowsErrorWhenRequestFails() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestingReviewListFailure", "-UITestingOpenReviews"]
        app.launch()

        XCTAssertTrue(
            app.staticTexts["The server is unavailable. Please try again later."]
                .waitForExistence(timeout: 4)
        )
    }

    @MainActor
    func testMovieDetailHidesTrailerButtonWhenMissing() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestingTrailerMissing", "-UITestingOpenDetail"]
        app.launch()

        XCTAssertTrue(app.staticTexts["What a lovely day."].waitForExistence(timeout: 4))
        XCTAssertFalse(app.buttons["Watch trailer"].exists)
    }

    @MainActor
    func testMovieDetailOpensTrailer() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITesting", "-UITestingOpenDetail"]
        app.launch()

        let trailerButton = app.buttons["Watch trailer"]
        XCTAssertTrue(trailerButton.waitForExistence(timeout: 4))
        trailerButton.tap()

        XCTAssertTrue(app.buttons["Open in YouTube"].waitForExistence(timeout: 4))
    }

    @MainActor
    func testMovieListLoadsNextPageWithoutRetryOnSlowNetwork() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestingSlowNetwork"]
        app.launch()

        let action = app.buttons["Action"]
        XCTAssertTrue(action.waitForExistence(timeout: 4))
        action.tap()

        let firstMovie = app.staticTexts["Mad Max: Fury Road"]
        XCTAssertTrue(firstMovie.waitForExistence(timeout: 4))

        let nextPageMovie = app.staticTexts["The Matrix"]
        if !nextPageMovie.exists {
            app.swipeUp()
        }

        XCTAssertTrue(nextPageMovie.waitForExistence(timeout: 4))
        XCTAssertFalse(app.staticTexts["Could not load more movies."].exists)
    }

    @MainActor
    func testReviewListLoadsNextPageWithoutRetryOnSlowNetwork() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestingSlowNetwork", "-UITestingOpenReviews"]
        app.launch()

        let nextAuthor = app.staticTexts["Second"]
        if !nextAuthor.waitForExistence(timeout: 2) {
            app.swipeUp()
        }

        XCTAssertTrue(nextAuthor.waitForExistence(timeout: 6))
        XCTAssertFalse(app.staticTexts["Could not load more reviews."].exists)
    }

    @MainActor
    func testMovieListPullToRefreshKeepsContentVisible() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestingSlowNetwork"]
        app.launch()

        let action = app.buttons["Action"]
        XCTAssertTrue(action.waitForExistence(timeout: 4))
        action.tap()

        let firstMovie = app.staticTexts["Mad Max: Fury Road"]
        XCTAssertTrue(firstMovie.waitForExistence(timeout: 4))

        let list = app.collectionViews.firstMatch
        XCTAssertTrue(list.waitForExistence(timeout: 2))
        list.swipeDown(velocity: .fast)

        XCTAssertTrue(firstMovie.waitForExistence(timeout: 4))
        XCTAssertFalse(app.staticTexts["Could not load movies"].exists)
    }

    @MainActor
    func testMovieDetailShowsRealTitleWithoutPlaceholder() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestingOpenDetail", "-UITestingSlowNetwork"]
        app.launch()

        XCTAssertFalse(app.navigationBars["Movie"].exists)
        XCTAssertTrue(app.navigationBars["Mad Max: Fury Road"].waitForExistence(timeout: 4))
    }
}
