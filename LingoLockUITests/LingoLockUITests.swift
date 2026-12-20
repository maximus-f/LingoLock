import XCTest

final class LingoLockUITests: XCTestCase {
    @MainActor
    func testReviewAndReveal() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()
        let title = app.staticTexts["wordTitle"]
        XCTAssertTrue(title.waitForExistence(timeout: 10))
        let first = title.label
        XCTAssertTrue(app.buttons["pronounce"].exists)
        app.buttons["again"].tap()
        XCTAssertTrue(app.buttons["showAnswer"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["reviewStatus"].label.contains(first))
        XCTAssertNotEqual(first, title.label)
        XCTAssertFalse(app.staticTexts["definition"].exists)
        XCTAssertFalse(app.staticTexts["translation"].exists)
        app.buttons["showAnswer"].tap()
        XCTAssertTrue(app.staticTexts["definition"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["translation"].exists)
        app.buttons["gotIt"].tap()
        XCTAssertTrue(app.buttons["showAnswer"].waitForExistence(timeout: 5))
        app.buttons["backToWidget"].tap()
        XCTAssertTrue(app.buttons["openWidgetGuide"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testSearchForEnglishMeaning() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()
        let vocabulary = app.buttons["openVocabulary"]
        XCTAssertTrue(vocabulary.waitForExistence(timeout: 10))
        vocabulary.tap()
        let search = app.searchFields.firstMatch
        XCTAssertTrue(search.waitForExistence(timeout: 5))
        search.tap()
        search.typeText("challenge")
        let result = app.buttons["word-la sfida"]
        XCTAssertTrue(result.waitForExistence(timeout: 5))
        result.tap()
        XCTAssertTrue(app.buttons["backToWidget"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["wordTitle"].label, "la sfida")
        XCTAssertEqual(app.staticTexts["definition"].label, "challenge")
    }
}
