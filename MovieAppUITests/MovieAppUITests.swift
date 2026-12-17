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

        XCTAssertTrue(app.buttons["Action"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons["Comedy"].exists)
        XCTAssertTrue(app.buttons["Drama"].exists)
    }

    @MainActor
    func testTappingGenreShowsPlaceholder() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITesting"]
        app.launch()

        let action = app.buttons["Action"]
        XCTAssertTrue(action.waitForExistence(timeout: 10))
        action.tap()

        XCTAssertTrue(app.staticTexts["Movies coming soon"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testGenreListKeepsStateAfterNavigationReturn() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestingSuccessThenFailure"]
        app.launch()

        let action = app.buttons["Action"]
        XCTAssertTrue(action.waitForExistence(timeout: 10))
        action.tap()
        XCTAssertTrue(app.staticTexts["Movies coming soon"].waitForExistence(timeout: 5))

        app.navigationBars.buttons.firstMatch.tap()

        XCTAssertTrue(action.waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["The server is unavailable. Please try again later."].exists)
    }

    @MainActor
    func testGenreListShowsErrorAndRetries() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestingFailureThenSuccess"]
        app.launch()

        XCTAssertTrue(
            app.staticTexts["The server is unavailable. Please try again later."]
                .waitForExistence(timeout: 10)
        )

        app.buttons["Try again"].tap()

        XCTAssertTrue(app.buttons["Action"].waitForExistence(timeout: 10))
    }

    @MainActor
    func testOfflineGenreListShowsBanner() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestingOffline"]
        app.launch()

        XCTAssertTrue(app.staticTexts["Showing saved data. Connect to refresh."].waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons["Action"].exists)
    }
}
